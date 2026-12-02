@testable import RuleSteward
import XCTest

/// Planning a walk up to a foe others
/// stand in front of, or behind a pillar
/// (from 0.0.26).
final class PlanTests: XCTestCase {
  /// G (large, 4 m of movement) left of
  /// the pillars; K (large) right of
  /// them, W (small) and O just left of
  /// K; I and T far off.
  private let battle = Battle(
    party: [
      Fixtures.unit(
        "G", move: 400, size: .large
      ),
      Fixtures.unit(
        "W", speed: 50, size: .small
      ),
      Fixtures.unit("O", speed: 50),
    ],
    foes: [
      Fixtures.unit(
        "K", speed: 50, size: .large
      ),
      Fixtures.unit("I", speed: 50),
      Fixtures.unit("T", speed: 50),
    ],
    arena: .pillars,
    places: [
      Point(x: 480, y: 296),
      Point(x: 800, y: 397),
      Point(x: 800, y: 462),
      Point(x: 943, y: 397),
      Point(x: 880, y: 95),
      Point(x: 858, y: 694),
    ]
  )

  /// Aimed at the spot touching K on G's
  /// side (behind W): the plan walks round
  /// W to the move area's spot nearest it,
  /// above W, clear of the pillar.
  func testWalksUpToABlockedFoe() throws {
    let foe = battle.units[3]
    let aim = foe.place.toward(
      battle.units[0].place, by: 140
    )
    let spot = try XCTUnwrap(
      battle.reachable(toward: aim)
    )
    XCTAssertEqual(
      spot, Point(x: 800, y: 300)
    )
    XCTAssertEqual(
      battle.cost(to: spot), 329
    )
  }

  /// W (small, 8 m of movement) right of
  /// the lower right pillar, T beyond it,
  /// G, O and I about: the plan to touch
  /// T goes round the pillar, not into it
  /// (from 0.0.26).
  func testWalksRoundAPillar() throws {
    let field = Battle(
      party: [
        Fixtures.unit(
          "W", move: 800, size: .small
        ),
        Fixtures.unit(
          "G", speed: 50, size: .large
        ),
        Fixtures.unit("O", speed: 50),
      ],
      foes: [
        Fixtures.unit("T", speed: 50),
        Fixtures.unit("I", speed: 50),
      ],
      arena: .pillars,
      places: [
        Point(x: 1099, y: 397),
        Point(x: 873, y: 362),
        Point(x: 800, y: 462),
        Point(x: 859, y: 697),
        Point(x: 885, y: 95),
      ]
    )
    let foe = field.units[3]
    let aim = foe.place.toward(
      field.units[0].place, by: 65
    )
    let spot = try XCTUnwrap(
      field.reachable(toward: aim)
    )
    // The spot touching T toward W is in
    // the pillar: below it, by T, carried
    // on as close as it goes.
    XCTAssertEqual(
      spot, Point(x: 937, y: 677)
    )
  }
}
