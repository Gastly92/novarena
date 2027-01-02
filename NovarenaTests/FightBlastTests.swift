@testable import Novarena
import RuleSteward
import XCTest

/// Skills aimed at a spot (0.0.95):
/// Rosie's Falling Star in the fen, her
/// at (400, 200), Gerald at (814, 274)
/// behind a pillar, Oswin at (1100, 600).
@MainActor
final class FightBlastTests: XCTestCase {
  private let reeds = Point(x: 565, y: 400)
  private let byGerald = Point(
    x: 760, y: 330
  )

  /// The stage: Falling Star planned on
  /// the empty reeds, in reach, its
  /// area drawn, catching no one; used,
  /// the reeds catch fire.
  func testEmptyReeds() {
    let fight = Fight(stage: .blasting)
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertEqual(fight.chosen, 1)
    XCTAssertEqual(
      fight.aimed,
      Action(1, on: 0, at: reeds)
    )
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.canUse)
    XCTAssertEqual(
      fight.reachSays, "In reach"
    )
    XCTAssertEqual(
      fight.useTitle, "Use Falling Star"
    )
    XCTAssertEqual(
      fight.rowPreview(1),
      ["Catches no one"]
    )
    XCTAssertEqual(
      fight.drawing.blast,
      ArenaDrawing.Ring(
        center: reeds, radius: 75
      )
    )
    XCTAssertEqual(fight.blast(1), 75)
    XCTAssertNil(fight.blast(0))
    XCTAssertNil(fight.blast(9))
    XCTAssertNil(fight.blast(nil))
    fight.use()
    XCTAssertTrue(
      fight.battle.log.contains(.ground(
        "Reeds", becomes: "Burning reeds"
      ))
    )
    XCTAssertNil(fight.drawing.blast)
  }

  /// A tap on the ground aims it there:
  /// beside Gerald, it catches him, and
  /// not Oswin; a spot out of reach is
  /// walked into reach of, and Cancel
  /// puts the plan back.
  func testTapAims() {
    let fight = Fight(stage: .blasting)
    fight.tap(byGerald)
    XCTAssertEqual(
      fight.aimed?.spot, byGerald
    )
    XCTAssertTrue(fight.canUse)
    XCTAssertTrue(
      fight.rowPreview(1).contains(
        "The blast catches Gerald"
      )
    )
    XCTAssertTrue(fight.inReach(2))
    XCTAssertFalse(fight.inReach(3))
    XCTAssertNotNil(fight.projection(on: 2))
    let far = Point(x: 900, y: 400)
    fight.tap(far)
    XCTAssertEqual(fight.aimed?.spot, far)
    XCTAssertEqual(
      fight.ghost, Point(x: 439, y: 216)
    )
    XCTAssertTrue(fight.canUse)
    fight.cancel()
    XCTAssertNil(fight.ghost)
    XCTAssertNil(fight.aimed)
    XCTAssertEqual(
      fight.useHint,
      """
      Pick a spot: tap the ground, or \
      a unit
      """
    )
    XCTAssertFalse(fight.canAim(at: 0))
    XCTAssertTrue(fight.canAim(at: 2))
  }

  /// A tap on a unit aims where it
  /// stands: Gerald, behind a pillar,
  /// is out of sight, and no straight
  /// walk gets him in it; Oswin is too
  /// far this turn, so she walks toward
  /// him and it stays out of reach. A
  /// tap on herself leaves the plan.
  func testTapOnAUnit() {
    let fight = Fight(stage: .blasting)
    let gerald = fight.battle.units[2].place
    fight.tap(gerald)
    XCTAssertEqual(fight.aimed?.spot, gerald)
    XCTAssertEqual(fight.aimed?.target, 0)
    XCTAssertNil(fight.ghost)
    XCTAssertFalse(fight.canUse)
    XCTAssertEqual(
      fight.reachSays, "Out of sight"
    )
    XCTAssertFalse(fight.canGetInReach)
    fight.select(0)
    XCTAssertEqual(fight.aimed?.spot, gerald)
    fight.select(3)
    XCTAssertEqual(
      fight.aimed?.spot,
      Point(x: 1100, y: 600)
    )
    XCTAssertEqual(
      fight.ghost, Point(x: 653, y: 347)
    )
    XCTAssertFalse(fight.canUse)
    XCTAssertEqual(
      fight.reachSays, "Out of reach"
    )
  }

  /// A spot outside the arena isn't
  /// aimed at; nor is any spot by a
  /// skill for a unit.
  func testNotAimed() {
    let fight = Fight(stage: .blasting)
    fight.aim(spot: Point(x: -50, y: 400))
    XCTAssertEqual(fight.aimed?.spot, reeds)
    fight.choose(0)
    XCTAssertNil(fight.aimed)
    fight.aim(spot: reeds)
    XCTAssertNil(fight.aimed)
    XCTAssertNil(fight.drawing.blast)
  }

  /// A foe picked before the skill is:
  /// its row previews the blast where
  /// the foe stands, catching it, and
  /// doesn't say Rosie takes it
  /// instead; the same once it's
  /// picked and planned there (Dot's
  /// review).
  func testPreviewsOnAFoe() {
    let battle = Battle(
      party: [.rosie],
      foes: [.oswin],
      places: [
        Point(x: 400, y: 400),
        Point(x: 800, y: 400),
      ]
    )
    let fight = Fight(
      battle, settings: .manual
    )
    fight.select(1)
    let before = fight.preview(
      of: 1, with: 1
    )
    XCTAssertEqual(
      before.first,
      "The blast catches Oswin"
    )
    fight.choose(1)
    XCTAssertEqual(
      fight.aimed?.spot,
      Point(x: 800, y: 400)
    )
    XCTAssertEqual(
      fight.preview(of: 1), before
    )
  }

  /// A, with no movement, a poke that
  /// reaches nobody and a bomb it can
  /// aim at the ground: with turns
  /// ending by themselves, committing
  /// doesn't end its turn, as the bomb
  /// is still to use (Dot's review);
  /// without the bomb, it ends.
  func testBlastKeepsTheTurn() {
    let poke = Ability(
      "Poke",
      power: 6,
      kind: .crush,
      discipline: .unarmed,
      reach: .melee(10)
    )
    let bomb = Ability(
      "Bomb",
      power: 100,
      kind: .burn,
      discipline: .unarmed,
      reach: .ranged(300),
      aim: .blast(radius: 100)
    )
    let fights = [[poke, bomb], [poke]].map {
      var settings = Settings()
      settings.autoParty = false
      return Fight(
        Battle(
          party: [unit("A", 150, $0)],
          foes: [unit("B", 100, [poke])]
        ),
        settings: settings
      )
    }
    fights[0].commit()
    XCTAssertEqual(fights[0].actor?.id, 0)
    XCTAssertFalse(fights[0].isPlayed)
    fights[1].commit()
    XCTAssertTrue(fights[1].isPlayed)
  }

  /// A unit with no movement.
  private func unit(
    _ name: String,
    _ speed: Int,
    _ abilities: [Ability]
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
      abilities: abilities
    )
  }
}
