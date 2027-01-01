@testable import RuleSteward
import XCTest

/// How the minds use a hex (0.0.91).
final class HexMindTests: XCTestCase {
  /// The plain mind doesn't lay it on a
  /// foe whose outermost layer stops it.
  func testMindSkipsStopped() {
    let fight = Hexes.battle(
      layers: Hexes.shielded(100)
    )
    XCTAssertEqual(
      fight.plainChoice?.bonuses, []
    )
  }

  /// The plain mind lays it on the foe
  /// it hits, first, so the hit lands
  /// harder; and not again while it
  /// lasts. The tactical mind too.
  func testMind() throws {
    var fight = Hexes.battle()
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(
      turn.opens, [Action(1, on: 2)]
    )
    XCTAssertEqual(turn.bonuses, [])
    XCTAssertEqual(
      fight.tacticalChoice?.opens,
      turn.opens
    )
    try fight.act(turn)
    XCTAssertEqual(
      fight.units[2].layers, [885]
    )
    let next = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(next.opens, [])
    XCTAssertEqual(next.bonuses, [])
  }

  /// The plain mind keeps mana for its
  /// dearest skill: Maren, full, lays
  /// Condemn with her mace (70 left for
  /// Pillar of Light's 50), not once
  /// she's down to 79.
  func testMindKeepsMana() {
    var fight = Battle(
      party: [.maren],
      foes: [.gorrum],
      places: Fixtures.together(2)
    )
    fight.units[1].nextTurn = 10_000
    XCTAssertEqual(
      fight.plainChoice,
      Turn(
        opens: [Action(3, on: 1)],
        action: Action(0, on: 1)
      )
    )
    fight.units[0].pools[1] = 64
    XCTAssertEqual(
      fight.plainChoice,
      Turn(action: Action(0, on: 1))
    )
  }

  /// A hex on another foe than the one
  /// it hits (C, more worn) comes after
  /// the hit, as bonuses do.
  func testMindOnAnother() throws {
    var fight = Hexes.battle(
      more: [Fixtures.unit("C", speed: 50)]
    )
    fight.units[3].layers = [500]
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(
      turn.action, Action(0, on: 2)
    )
    XCTAssertEqual(turn.opens, [])
    XCTAssertEqual(
      turn.bonuses, [Action(1, on: 3)]
    )
  }

  /// Nor does it come first where the
  /// hit breaks the shield that would
  /// stop it: then after.
  func testMindAfterTheShield() throws {
    let fight = Hexes.battle(
      layers: Hexes.shielded(50)
    )
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(turn.opens, [])
    XCTAssertEqual(
      turn.bonuses, [Action(1, on: 2)]
    )
  }
}
