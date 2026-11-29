@testable import RuleSteward
import XCTest

final class BodyguardTests: XCTestCase {
  /// Gerald (id 0) and a bodyguard (id 1)
  /// beside him against two fast foes who
  /// act first, in the same round.
  private func battle() -> Battle {
    Battle(
      party: [
        Fixtures.unit("Gerald"),
        Fixtures.unit(
          "Guard", passives: [.bodyguard]
        ),
      ],
      foes: [
        Fixtures.unit("X", speed: 200),
        Fixtures.unit("Y", speed: 190),
      ],
      places: Fixtures.guarded + [
        Point(x: 950, y: 600),
      ]
    )
  }

  func testTakesFirstHitEachRound() throws {
    var fight = battle()
    try fight.act(0, on: 0)
    try fight.act(0, on: 0)
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] X",
        "  X: Poke → Gerald",
        "  Guard guards Gerald",
        "  Guard's Hide -9 (991)",
        "[52] Y",
        "  Y: Poke → Gerald",
        "  Gerald's Hide -9 (991)",
      ]
    )
  }

  func testDoesNotGuardItself() throws {
    var fight = battle()
    try fight.act(0, on: 1)
    XCTAssertFalse(
      Fixtures.lines(fight).contains {
        $0.contains("guards")
      }
    )
  }

  /// A bodyguard steps in only within
  /// `guardRange` of the ally, edge to
  /// edge.
  func testGuardsOnlyNear() throws {
    let edge = 2 * Size.medium.radius
    let near = Battle.guardRange + edge
    for (gap, guards) in [
      (near, true), (near + 1, false),
    ] {
      var fight = Battle(
        party: [
          Fixtures.unit("Gerald"),
          Fixtures.unit(
            "Guard", passives: [.bodyguard]
          ),
        ],
        foes: [
          Fixtures.unit("X", speed: 200),
        ],
        places: [
          Point(x: 300, y: 400),
          Point(x: 300 + gap, y: 400),
          Point(x: 300, y: 400 + edge),
        ]
      )
      try fight.act(0, on: 0)
      let lines = Fixtures.lines(fight)
      XCTAssertEqual(
        lines.contains {
          $0.contains("guards")
        },
        guards
      )
    }
  }
}
