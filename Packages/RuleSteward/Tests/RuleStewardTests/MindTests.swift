@testable import RuleSteward
import XCTest

/// The AI levels: basic is the plain
/// choice; tactical knocks out first, then
/// does the most, keeps out of known
/// danger, and focuses fire.
final class MindTests: XCTestCase {
  /// A unit that can't move (so it stays
  /// put), with `abilities`.
  private func still(
    _ name: String,
    hide: Int = 1000,
    abilities: [Ability] = [Fixtures.poke]
  ) -> Unit {
    Fixtures.unit(
      name,
      move: 0,
      hide: hide,
      abilities: abilities
    )
  }

  /// Basic is the plain choice.
  func testBasic() {
    let battle = Battle(
      party: [Fixtures.unit("A")],
      foes: [Fixtures.unit("B", speed: 50)]
    )
    XCTAssertEqual(
      battle.choice(by: .basic),
      battle.plainChoice
    )
  }

  /// A pokes B (exposed: a hit knocks it
  /// out) over C (whole): a knockout first,
  /// though C would lose more.
  func testKnocksOut() throws {
    let battle = Battle(
      party: [still("A")],
      foes: [
        Fixtures.unit(
          "B", speed: 50, hide: 0
        ),
        Fixtures.unit("C", speed: 50),
      ]
    )
    let turn = try XCTUnwrap(
      battle.choice(by: .tactical)
    )
    XCTAssertEqual(turn.action?.target, 1)
    XCTAssertNil(turn.before)
  }

  /// B and C both whole but B worn, the
  /// same poke on each: B (focus fire).
  func testFocuses() throws {
    var battle = Battle(
      party: [still("A")],
      foes: [
        Fixtures.unit("B", speed: 50),
        Fixtures.unit("C", speed: 50),
      ]
    )
    battle.units[1].layers = [500]
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(turn.action?.target, 1)
  }

  /// A beside B, who (as A's side has seen)
  /// only hits what touches it: A shoots
  /// from the edge of its reach, out of
  /// B's danger, rather than from where it
  /// stands.
  func testKeepsOutOfDanger() throws {
    let shot = Fixtures.hit(
      "Shot",
      power: 10,
      reach: .ranged(200)
    )
    let jab = Fixtures.hit(
      "Jab", power: 10, reach: .melee(10)
    )
    var battle = Battle(
      party: [
        Fixtures.unit(
          "A", abilities: [shot]
        ),
      ],
      foes: [
        still("B", abilities: [jab]),
      ],
      places: [
        Point(x: 400, y: 400),
        Point(x: 480, y: 400),
      ]
    )
    battle.units[1].shown = [0]
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(
      turn.before,
      battle.standoff(on: 1, with: 0)
    )
  }

  /// With nothing in reach, the plain
  /// choice's walk; once over, nothing.
  func testWalksOrStops() {
    let jab = Fixtures.hit(
      "Jab", power: 10, reach: .melee(10)
    )
    var battle = Battle(
      party: [
        Fixtures.unit(
          "A", abilities: [jab]
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)]
    )
    XCTAssertEqual(
      battle.tacticalChoice,
      battle.plainChoice
    )
    battle.playPlainly(
      party: .tactical, foes: .tactical
    )
    XCTAssertNotNil(battle.winner)
    XCTAssertNil(battle.tacticalChoice)
  }

  /// A healer with only a heal mends its
  /// worn ally.
  func testHeals() throws {
    let heal = Ability(
      "Heal",
      power: 30,
      kind: .mend,
      discipline: .unarmed,
      reach: Fixtures.far
    )
    var battle = Battle(
      party: [
        still("A", abilities: [heal]),
        Fixtures.unit("B", speed: 50),
      ],
      foes: [Fixtures.unit("C", speed: 50)]
    )
    battle.units[1].layers = [500]
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(turn.action?.target, 1)
  }
}
