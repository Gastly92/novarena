@testable import RuleSteward
import XCTest

/// No locks (B1, 0.0.91): a stun doesn't
/// land on a unit whose turn was pushed
/// back since it last acted.
final class StunTests: XCTestCase {
  /// A and C, each with a hit that
  /// stuns, against B, as quick; all on
  /// one spot.
  private var pair: Battle {
    let zap = Ability(
      "Zap",
      power: 100,
      kind: .shock,
      discipline: .unarmed,
      reach: Fixtures.far,
      inflicts: .stunned
    )
    return Battle(
      party: ["A", "C"].map {
        Fixtures.unit($0, abilities: [zap])
      },
      foes: [Fixtures.unit("B")],
      places: Fixtures.together(3)
    )
  }

  /// A second stun, 20 ticks.
  private let dazed = Status(
    "Dazed", effect: .stun(20), turns: 1
  )

  /// No locks (B1): stunned, B can't be
  /// stunned again by another stun, nor
  /// once the first is gone before it
  /// has acted; after its own turn, one
  /// lands again.
  func testStunsDontStack() throws {
    var battle = pair
    try battle.act(0, on: 2)
    XCTAssertTrue(battle.units[2].delayed)
    battle.units[2].statuses = []
    battle.units[1].nextTurn = 100
    battle.afflict(
      2, with: dazed, through: 0
    )
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B can't be Dazed again yet"
    )
    try battle.act(0, on: 2)
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B can't be Stunned again yet"
    )
    XCTAssertEqual(
      battle.units[2].nextTurn, 130
    )
    XCTAssertTrue(
      battle.units[2].statuses.isEmpty
    )
    try battle.act(Turn())
    XCTAssertFalse(battle.units[2].delayed)
    let before = battle.units[2].nextTurn
    try battle.act(0, on: 2)
    XCTAssertEqual(
      battle.units[2].nextTurn, before + 30
    )
    XCTAssertEqual(
      battle.units[2].statuses.map(\.status),
      [.stunned]
    )
  }
}
