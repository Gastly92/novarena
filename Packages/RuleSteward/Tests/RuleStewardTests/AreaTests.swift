@testable import RuleSteward
import XCTest

/// Where the unit on turn could walk to
/// and stop: its move area.
final class AreaTests: XCTestCase {
  /// A (300 cm of movement) at (400, 400),
  /// B far off, maybe a wall 1 by 2 m at
  /// 550-650 across, 300-500 down.
  private func battle(
    walled: Bool = false
  ) -> Battle {
    let wall = Wall(
      x: 550, y: 300, width: 100, height: 200
    )
    return Battle(
      party: [Fixtures.unit("A")],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: walled ? [wall] : []
      ),
      places: [
        Point(x: 400, y: 400),
        Point(x: 1300, y: 400),
      ]
    )
  }

  /// In the open: a circle of 3 m, spots
  /// every 20 cm, its edge in, past it
  /// out.
  func testOpen() {
    let area = battle().moveArea
    let spot = { (x: Int, y: Int) in
      area.contains(Point(x: x, y: y))
    }
    XCTAssertEqual(Battle.areaCell, 20)
    XCTAssertTrue(spot(400, 400))
    XCTAssertTrue(spot(700, 400))
    XCTAssertFalse(spot(720, 400))
    XCTAssertTrue(spot(400, 600))
  }

  /// A wall in the way: not in it, and
  /// not behind it, where the walk round
  /// is too long; beside it, still in.
  func testWalled() {
    let area = battle(walled: true).moveArea
    let spot = { (x: Int, y: Int) in
      area.contains(Point(x: x, y: y))
    }
    XCTAssertFalse(spot(600, 400))
    XCTAssertFalse(spot(700, 400))
    XCTAssertTrue(spot(500, 400))
    XCTAssertTrue(spot(400, 600))
  }

  /// With nobody on turn, no area.
  func testNoneOnceOver() {
    var over = Battle(
      party: [Fixtures.unit("A")],
      foes: [Fixtures.unit("B", hide: 0)],
      places: [
        Point(x: 400, y: 400),
        Point(x: 1100, y: 400),
      ]
    )
    over.playPlainly()
    XCTAssertTrue(over.moveArea.isEmpty)
  }
}
