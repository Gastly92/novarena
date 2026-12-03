@testable import RuleSteward
import XCTest

/// The ladders, solid faces and high
/// ground of the tower field.
final class TowerTests: XCTestCase {
  private let roof = Point(x: 750, y: 120)
  private let west = Point(x: 600, y: 120)
  private let east = Point(x: 900, y: 120)
  private let foot = Point(x: 750, y: 280)

  private func fight(
    at start: Point,
    size: Size = .medium,
    move: Int = 800
  ) -> Battle {
    Fixtures.field(
      Arena.towers.grounds,
      party: Fixtures.unit(
        "A", move: move, size: size
      ),
      at: start
    )
  }

  /// From either side, a walker can climb
  /// and descend. Only ascent costs extra.
  func testLadders() throws {
    for start in [west, east] {
      var battle = fight(at: start)
      XCTAssertEqual(
        battle.cost(to: roof), 250
      )
      try battle.move(to: roof)
      XCTAssertEqual(battle.moveLeft, 550)
      try battle.move(to: start)
      XCTAssertEqual(battle.moveLeft, 400)
    }
    let arena = Arena.towers
    XCTAssertEqual(arena.rise(at: roof), 100)
    XCTAssertEqual(arena.rise(at: foot), 0)
    XCTAssertEqual(
      arena.rise(at: Point(x: 750, y: 680)),
      100
    )
  }

  /// Shots cross the face, walks go round
  /// it to a ladder, in either direction.
  func testClosedFace() throws {
    for (start, end) in [
      (foot, roof), (roof, foot),
    ] {
      var battle = fight(at: start)
      XCTAssertTrue(
        battle.sees(from: start, to: end)
      )
      let legs = try XCTUnwrap(
        battle.path(to: end)
      )
      XCTAssertGreaterThan(legs.count, 1)
      var previous = start
      for leg in legs {
        XCTAssertTrue(battle.isClear(
          from: previous,
          to: leg,
          for: battle.units[0]
        ))
        previous = leg
      }
      try battle.move(to: end)
      XCTAssertEqual(
        battle.units[0].place, end
      )
    }
  }

  /// A straight climb would cost 260;
  /// the detour does not fit in 300.
  func testMoveArea() {
    let short = fight(at: foot, move: 300)
    let edge = Point(x: 740, y: 120)
    XCTAssertFalse(
      short.moveArea.contains(edge)
    )
    XCTAssertTrue(
      fight(at: foot).moveArea.contains(edge)
    )
  }

  /// A heavy unit cannot climb or pass
  /// through on the way somewhere else.
  func testHeavyWalksAround() throws {
    let start = Point(x: 540, y: 120)
    let end = Point(x: 960, y: 120)
    var big = fight(
      at: start, size: .large, move: 1500
    )
    XCTAssertThrowsError(
      try big.move(to: roof)
    )
    XCTAssertFalse(
      big.moveArea.contains(
        Point(x: 740, y: 120)
      )
    )
    let route = try XCTUnwrap(
      big.path(to: end)
    )
    XCTAssertGreaterThan(route.count, 1)
    try big.move(to: end)
    XCTAssertEqual(big.units[0].place, end)
  }
}
