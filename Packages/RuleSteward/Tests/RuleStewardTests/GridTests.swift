@testable import RuleSteward
import XCTest

/// The hidden grid: shortest routes spot
/// to spot.
final class GridTests: XCTestCase {
  private func route(
    from start: Point,
    to end: Point,
    fits: (Point) -> Bool = { _ in true }
  ) -> [Point]? {
    Grid.route(
      width: 100,
      height: 100,
      from: start,
      to: end
    ) { fits($0) ? .plain : nil }
  }

  /// Straight along the top edge, every
  /// 20 cm; nowhere to go if already
  /// there (ends kept on the grid).
  func testStraight() {
    XCTAssertEqual(
      route(
        from: place(0, 0),
        to: place(60, 0)
      ),
      [
        place(20, 0),
        place(40, 0),
        place(60, 0),
      ]
    )
    XCTAssertEqual(
      route(
        from: place(-30, -30),
        to: place(2, 3)
      ),
      []
    )
  }

  /// A diagonal step never cuts a closed
  /// corner.
  func testCorners() {
    let closed = place(20, 0)
    XCTAssertEqual(
      route(
        from: place(0, 0),
        to: place(20, 20)
      ) { $0 != closed },
      [place(0, 20), place(20, 20)]
    )
  }

  /// Round a wall down the middle, open
  /// only at the bottom; no way when
  /// nothing is open.
  func testAround() throws {
    let path = try XCTUnwrap(
      route(
        from: place(0, 0),
        to: place(100, 0)
      ) { $0.x != 60 || $0.y > 80 }
    )
    XCTAssertEqual(path.last, place(100, 0))
    XCTAssertTrue(path.contains {
      $0.x == 60 && $0.y == 100
    })
    XCTAssertNil(
      route(
        from: place(0, 0),
        to: place(60, 0)
      ) { _ in false }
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
