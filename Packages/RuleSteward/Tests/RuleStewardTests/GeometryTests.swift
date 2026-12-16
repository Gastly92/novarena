@testable import RuleSteward
import XCTest

/// Distances, sizes and reach, in whole
/// numbers.
final class GeometryTests: XCTestCase {
  func testRoots() {
    XCTAssertEqual(Geometry.root(0), 0)
    XCTAssertEqual(Geometry.root(15), 3)
    XCTAssertEqual(Geometry.root(16), 4)
    XCTAssertEqual(Geometry.rootUp(15), 4)
    XCTAssertEqual(Geometry.rootUp(16), 4)
    XCTAssertEqual(
      Geometry.root(Int.max), 3_037_000_499
    )
  }

  /// The arena is a running track: a
  /// spot in a corner that a rectangle
  /// would hold is past the curved wall,
  /// and pulled in toward the spine. A
  /// unit wider than the arena fits
  /// nowhere.
  func testOval() {
    let arena = Arena.open
    let inside = [
      Point(x: 400, y: 40),
      Point(x: 40, y: 400),
      Point(x: 1100, y: 760),
    ]
    for spot in inside {
      XCTAssertTrue(
        arena.holds(spot, size: .medium)
      )
      XCTAssertEqual(
        arena.clamp(spot, radius: 40), spot
      )
    }
    let corner = Point(x: 60, y: 100)
    XCTAssertFalse(
      arena.holds(corner, size: .medium)
    )
    XCTAssertEqual(
      arena.clamp(
        Point(x: 0, y: 0), radius: 40
      ),
      Point(x: 146, y: 146)
    )
    let tiny = Arena(width: 200, height: 200)
    XCTAssertFalse(
      tiny.holds(
        Point(x: 100, y: 100), size: .huge
      )
    )
  }

  /// Never further than asked, and never
  /// past the goal.
  func testToward() {
    let start = Point(x: 0, y: 0)
    let goal = Point(x: 300, y: 400)
    let step = start.toward(goal, by: 100)
    XCTAssertEqual(step, Point(x: 60, y: 80))
    XCTAssertLessThanOrEqual(
      start.squared(to: step), 100 * 100
    )
    XCTAssertEqual(
      start.toward(goal, by: 600), goal
    )
    XCTAssertEqual(
      goal.description, "(300, 400)"
    )
  }

  func testSizes() {
    let radii = [
      Size.small, .medium, .large, .huge,
    ].map(\.radius)
    XCTAssertEqual(radii, [25, 40, 70, 120])
  }

  /// Melee reaches from edge to edge;
  /// ranged from the middle to the
  /// target's edge.
  func testReachLimits() {
    XCTAssertEqual(
      Reach.melee(50).limit(
        from: 25, to: 70
      ),
      145
    )
    XCTAssertEqual(
      Reach.ranged(500).limit(
        from: 25, to: 70
      ),
      570
    )
  }
}
