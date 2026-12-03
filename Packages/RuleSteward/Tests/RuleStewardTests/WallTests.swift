@testable import RuleSteward
import XCTest

/// Walls: what overlaps them, what walks
/// through them, and pushing out of them.
final class WallTests: XCTestCase {
  /// A metre square, its corner at 100,
  /// 100.
  private let wall = Wall(
    x: 100, y: 100, width: 100, height: 100
  )

  /// Touching isn't overlapping.
  func testOverlaps() {
    XCTAssertFalse(wall.overlaps(
      place(60, 150), radius: 40
    ))
    XCTAssertTrue(wall.overlaps(
      place(61, 150), radius: 40
    ))
  }

  /// A walk through it, into it or past a
  /// corner too near is blocked; one past
  /// its side or a corner with room isn't.
  func testBlocks() {
    let blocked = [
      (place(0, 150), place(300, 150)),
      (place(150, 150), place(400, 0)),
      (place(0, 150), place(150, 150)),
      (place(0, 95), place(300, 95)),
    ]
    for (start, end) in blocked {
      XCTAssertTrue(wall.blocks(
        from: start, to: end, radius: 10
      ))
    }
    let open = [
      (place(0, 0), place(300, 0)),
      (place(0, 180), place(180, 0)),
    ]
    for (start, end) in open {
      XCTAssertFalse(wall.blocks(
        from: start, to: end, radius: 10
      ))
    }
    XCTAssertTrue(wall.blocks(
      from: place(0, 180),
      to: place(180, 0),
      radius: 20
    ))
  }

  /// Out of it: straight away from it if
  /// the middle is outside, else out the
  /// nearest side.
  func testPushes() {
    let spots = [
      (place(60, 150), place(50, 150)),
      (place(110, 150), place(50, 150)),
      (place(190, 150), place(250, 150)),
      (place(150, 110), place(150, 50)),
      (place(150, 190), place(150, 250)),
    ]
    for (spot, out) in spots {
      XCTAssertEqual(
        wall.pushed(spot, radius: 50), out
      )
    }
  }

  /// Near a line: before its start, past
  /// its end, or beside it.
  func testNear() {
    let start = place(10, 0)
    let end = place(20, 0)
    let near = { (point: Point, gap: Int) in
      Geometry.isNear(
        point,
        from: start,
        to: end,
        within: gap
      )
    }
    XCTAssertTrue(near(place(0, 0), 11))
    XCTAssertFalse(near(place(0, 0), 10))
    XCTAssertTrue(near(place(30, 0), 11))
    XCTAssertTrue(near(place(15, 5), 6))
    XCTAssertFalse(near(place(15, 5), 5))
  }

  /// The pillars arena: four, clear of
  /// where the sides deploy.
  func testPillars() {
    let arena = Arena.pillars
    XCTAssertEqual(arena.walls.count, 4)
    let spots = arena.deploy(
      party: 3, foes: 3
    )
    for spot in spots {
      XCTAssertTrue(
        arena.holds(spot, size: .huge)
      )
    }
    XCTAssertFalse(arena.holds(
      place(600, 200), size: .medium
    ))
    XCTAssertEqual(
      arena.wall(
        at: place(600, 200), size: .medium
      ),
      arena.walls[0]
    )
  }
}

/// The spot `x`, `y`, on the ground.
private func place(
  _ x: Int,
  _ y: Int
) -> Point {
  Point(x: x, y: y)
}
