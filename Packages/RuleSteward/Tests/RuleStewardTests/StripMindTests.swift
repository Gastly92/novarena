@testable import RuleSteward
import XCTest

/// How the minds use a strip and a prey
/// (0.0.92).
final class StripMindTests: XCTestCase {
  /// The plain mind hunts the hexed: the
  /// shot (120) on a foe with no hex,
  /// the hunt (100, half more) on one
  /// Condemned.
  func testHuntsTheHexed() {
    var fight = Strips.battle()
    XCTAssertEqual(
      fight.plainChoice?.action,
      Action(0, on: 2)
    )
    fight.units[2].statuses = Strips.on(
      [.condemned]
    )
    XCTAssertEqual(
      fight.plainChoice?.action,
      Action(5, on: 2)
    )
  }

  /// The plain mind's bonus dispel goes
  /// on the foe with something to take
  /// off, though it takes a quarter
  /// less.
  func testDispelsTheEnchanted() {
    var fight = Strips.battle(
      [Strips.shot, Strips.all[1]],
      more: [Fixtures.unit("C", speed: 50)]
    )
    fight.units[3].statuses = Strips.on(
      [.shrouded]
    )
    XCTAssertEqual(
      fight.plainChoice?.bonuses,
      [Action(1, on: 3)]
    )
  }

  /// A dispel that wouldn't land counts
  /// for nothing (Dot's review): with
  /// the Shrouded foe warded, or immune
  /// to the hit, the bonus goes on the
  /// other, which it wears.
  func testSkipsADispelThatFails() {
    let stone = Layer(
      "Shell",
      material: .stone,
      points: 1000,
      matchups: [.crush: .immune]
    )
    let foes = [
      Fixtures.unit("C", speed: 50),
      Fixtures.unit(
        "D", speed: 50, layers: [stone]
      ),
    ]
    var fight = Strips.battle(
      [Strips.shot, Strips.all[1]],
      more: foes
    )
    fight.units[3].statuses = Strips.on(
      [.shrouded]
    )
    fight.units[3].wards = 1
    fight.units[4].statuses = Strips.on(
      [.shrouded]
    )
    XCTAssertEqual(
      fight.plainChoice?.bonuses,
      [Action(1, on: 2)]
    )
  }

  /// The plain mind cleanses an ally of
  /// what harms it, but spends nothing
  /// on a stun, whose wait is served.
  func testCleansesWhatHarms() {
    var fight = Strips.battle(
      [Strips.shot, Strips.all[3]]
    )
    fight.units[1].statuses = Strips.on(
      [.stunned]
    )
    XCTAssertEqual(
      fight.plainChoice?.bonuses, []
    )
    fight.units[1].statuses = Strips.on(
      [.burning]
    )
    XCTAssertEqual(
      fight.plainChoice?.bonuses,
      [Action(1, on: 1)]
    )
  }

  /// The tactical mind weighs what a
  /// main action takes off: a dispel
  /// (100) on a Shrouded foe beats the
  /// shot (120).
  func testTacticalDispels() {
    let unweave = Ability(
      "Unweave",
      power: 100,
      kind: .crush,
      discipline: .unarmed,
      reach: Fixtures.far,
      strips: .newest
    )
    var fight = Strips.battle(
      [Strips.shot, unweave]
    )
    XCTAssertEqual(
      fight.tacticalChoice?.action,
      Action(0, on: 2)
    )
    fight.units[2].statuses = Strips.on(
      [.shrouded]
    )
    XCTAssertEqual(
      fight.tacticalChoice?.action,
      Action(1, on: 2)
    )
  }

  /// What taking a status off is worth:
  /// nothing for a stun; a might or a
  /// shelter 4 a percent a turn, either
  /// way; else what it's worth to
  /// leave.
  func testRelief() {
    let worths = [
      Effect.stun(30),
      .might(125),
      .shelter(75),
      .shelter(125),
      .harm(150, .burn),
      .tax(125),
      .hobble(50),
    ].map { $0.relief(for: 2, at: 100) }
    XCTAssertEqual(
      worths,
      [0, 200, 200, 200, 300, 200, 100]
    )
  }
}
