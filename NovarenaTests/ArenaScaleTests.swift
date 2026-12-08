@testable import Novarena
import XCTest

/// How the arena is drawn at a slant:
/// steps across the floor to screen
/// points and back, and what it tells UI
/// tests.
final class ArenaScaleTests: XCTestCase {
  /// A spot's screen point, from the
  /// view's middle at a point a cm: along
  /// the arena's length is up and right,
  /// across it down and right, half as
  /// far down as across.
  func testLocation() {
    let point = ArenaScale.location(
      x: 200,
      y: 150,
      centre: (100, 200),
      middle: CGPoint(x: 200, y: 150),
      zoom: 1
    )
    XCTAssertEqual(
      point.x, 235.355, accuracy: 0.001
    )
    XCTAssertEqual(
      point.y, 96.967, accuracy: 0.001
    )
  }

  /// A step across the floor goes back
  /// from the screen to where it was, at
  /// any zoom.
  func testStepBack() {
    let screen = ArenaScale.offset(
      x: 120, y: -45, zoom: 1.7
    )
    let back = ArenaScale.step(
      screen, zoom: 1.7
    )
    XCTAssertEqual(
      back.x, 120, accuracy: 0.001
    )
    XCTAssertEqual(
      back.y, -45, accuracy: 0.001
    )
  }

  /// What the arena tells UI tests of its
  /// clear area and zoom reads back;
  /// nothing else does.
  func testSays() throws {
    let said = ArenaScale.says(
      centre: (120, 340),
      area: CGRect(
        x: 0,
        y: 80.4,
        width: 390,
        height: 500
      ),
      zoom: 1.25,
      down: 200.4
    )
    XCTAssertEqual(
      said, "120 340 0 80 390 500 125 200"
    )
    let back = try XCTUnwrap(
      ArenaScale.probe(from: said)
    )
    XCTAssertEqual(back.centre.x, 120)
    XCTAssertEqual(back.centre.y, 340)
    XCTAssertEqual(back.zoom, 1.25)
    XCTAssertEqual(
      back.middle, CGPoint(x: 195, y: 200)
    )
    XCTAssertEqual(
      back.area,
      CGRect(
        x: 0, y: 80, width: 390, height: 500
      )
    )
    XCTAssertNil(ArenaScale.probe(from: ""))
  }
}
