@testable import Novarena
import RuleSteward
import XCTest

/// Units knocked out by fire they walk
/// into, on screen: their turn is over.
@MainActor
final class FightFireTests: XCTestCase {
  private let past = Point(x: 600, y: 400)

  /// A unit with one poke that reaches
  /// anyone, and `move` of movement.
  private func unit(
    _ name: String,
    speed: Int,
    move: Int = 0
  ) -> RuleSteward.Unit {
    RuleSteward.Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: [
        Layer(
          "Hide",
          material: .flesh,
          points: 1000
        ),
      ],
      abilities: [
        Ability(
          "Poke",
          power: 6,
          kind: .crush,
          discipline: .unarmed,
          reach: .ranged(10_000)
        ),
      ],
      pools: [
        Pool(.movement, maximum: move),
      ]
    )
  }

  /// A, first to act, left of a deadly
  /// fire from wall to wall, and B, next,
  /// right of it; E on A's side, last. A
  /// is a foe if `foe`.
  private func fight(
    foe: Bool = false
  ) -> Fight {
    let walks = [
      unit("A", speed: 200, move: 400),
      unit("E", speed: 50),
    ]
    let stays = [unit("B", speed: 100)]
    let left = [
      Point(x: 300, y: 400),
      Point(x: 100, y: 100),
    ]
    let right = [Point(x: 900, y: 400)]
    let fire = Ground(
      x: 400,
      y: 0,
      width: 100,
      height: 800,
      name: "Vents",
      footing: .burning(50_000)
    )
    return Fight(
      Battle(
        party: foe ? stays : walks,
        foes: foe ? walks : stays,
        arena: Arena(
          width: 1500,
          height: 800,
          grounds: [fire]
        ),
        places: foe
          ? right + left : left + right
      ),
      settings: .manual
    )
  }

  /// Checks that A fell in the fire, B's
  /// turn came, and no plan is left.
  private func checkFell(_ fight: Fight) {
    let first = fight.battle.units
      .first { $0.unit.name == "A" }
    XCTAssertEqual(first?.isUp, false)
    XCTAssertEqual(first?.place.x, 400)
    XCTAssertEqual(
      fight.actor?.unit.name, "B"
    )
    XCTAssertNil(fight.ghost)
    XCTAssertNil(fight.aimed)
    XCTAssertTrue(
      fight.pops(fight.battle.log[...])
        .contains { $0.amount == -1000 }
    )
  }

  /// Walked into the fire by hand, with
  /// Move or as the turn ends, it falls
  /// and the foe's turn comes.
  func testFallsMoving() {
    let moved = fight()
    moved.place(past)
    XCTAssertEqual(moved.ghost, past)
    moved.commit()
    checkFell(moved)
    XCTAssertTrue(moved.isPlayed)
    let ended = fight()
    ended.place(past)
    ended.endTurn()
    checkFell(ended)
  }

  /// A skill planned from past the fire
  /// (Dot's review): it wouldn't be used,
  /// so the plan says why, on the skill
  /// and on the move, and Use does
  /// nothing. An ally still can't be
  /// aimed at.
  func testWarnsOfTheFire() {
    let fight = fight()
    let says = """
      Fire on the way would knock it out
      """
    fight.place(past)
    XCTAssertEqual(fight.moveStatus, says)
    fight.choose(0)
    XCTAssertFalse(fight.canAim(at: 1))
    XCTAssertTrue(fight.canAim(at: 2))
    fight.target(1)
    XCTAssertNil(fight.aimed)
    fight.target(2)
    XCTAssertFalse(fight.inReach(2))
    XCTAssertFalse(fight.canUse)
    XCTAssertEqual(fight.reachSays, says)
    XCTAssertEqual(
      fight.preview(of: 2), [says]
    )
    XCTAssertNil(fight.projection(on: 2))
    XCTAssertFalse(
      fight.queueAfter.contains {
        $0.id == 0
      }
    )
    fight.use()
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertEqual(fight.ghost, past)
  }

  /// Ending the turn with that plan walks
  /// it, and the skill isn't used.
  func testFallsBeforeItsSkill() {
    let fight = fight()
    fight.place(past)
    fight.choose(0)
    fight.target(2)
    fight.endTurn()
    checkFell(fight)
    XCTAssertFalse(fight.showsSkills)
    XCTAssertEqual(
      fight.battle.units[2].layers, [1000]
    )
  }

  /// A foe's turn, played a step at a
  /// time: once it falls, the steps it
  /// had left go.
  func testFoeFalls() {
    let fight = fight(foe: true)
    XCTAssertTrue(fight.isPlayed)
    fight.steps = [
      .begin,
      .move(past),
      .use(Action(0, on: 0)),
      .end,
    ]
    fight.advance()
    fight.advance()
    checkFell(fight)
    XCTAssertTrue(fight.steps.isEmpty)
    XCTAssertFalse(fight.isPlayed)
  }
}
