@testable import RuleSteward
import XCTest

/// How the minds use the effects opened
/// up in 0.0.93.
final class EffectMindTests: XCTestCase {
  /// Tamsin dresses her wound once she
  /// has one, after her Focus (80
  /// stamina: 40, then 30), and not
  /// again while it's dressed.
  func testFieldDressing() throws {
    var fight = Battle(
      party: [.tamsin],
      foes: [.gorrum],
      places: Fixtures.together(2)
    )
    fight.units[1].nextTurn = 10_000
    XCTAssertEqual(
      fight.plainChoice?.bonuses,
      [Action(2, on: 0)]
    )
    fight.units[0].layers[0] = 1000
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(
      turn.bonuses,
      [Action(2, on: 0), Action(3, on: 0)]
    )
    try fight.act(turn)
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  Tamsin recovers: Bandaged",
        "  Tamsin's Leather +75 (1075)",
      ]
    )
    XCTAssertEqual(
      fight.plainChoice?.bonuses, []
    )
  }

  /// Maren, with Gorrum condemned
  /// already and nobody to mend, prays
  /// for Fervor with her mace (70 mana
  /// left for Pillar of Light's 50);
  /// not once she's down to 79, like
  /// her Condemn.
  func testFervor() {
    var fight = Battle(
      party: [.maren],
      foes: [.gorrum],
      places: Fixtures.together(2)
    )
    fight.units[1].nextTurn = 10_000
    fight.units[1].statuses = Strips.on(
      [.condemned]
    )
    XCTAssertEqual(
      fight.plainChoice,
      Turn(
        action: Action(0, on: 1),
        bonuses: [Action(4, on: 0)]
      )
    )
    fight.units[0].pools[1] = 64
    XCTAssertEqual(
      fight.plainChoice,
      Turn(action: Action(0, on: 1))
    )
  }
}
