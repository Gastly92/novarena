import XCTest

/// Moving the arena's camera: a drag pans
/// it, a pinch zooms it, and opening the
/// skills doesn't.
final class ArenaTests: XCTestCase {
  /// A drag that starts off the unit on
  /// turn pans the arena: its middle
  /// moves, and stays put through a tap.
  @MainActor
  func testPans() {
    let app = App.show(.battle)
    let before = app.arenaCentre
    XCTAssertNotNil(before)
    app.pan(right: -200, down: 100)
    let after = app.arenaCentre
    XCTAssertNotEqual(
      after?.x, before?.x
    )
    app.arenaPoint(across: 0.9, down: 0.9)
      .tap()
    XCTAssertEqual(
      app.arenaCentre?.x, after?.x
    )
  }

  /// Opening the skills, which grows the
  /// turn card, leaves the arena where it
  /// was.
  @MainActor
  func testHoldsForTheSkills() {
    let app = App.show(.battle)
    let before = app.arenaMiddle
    XCTAssertNotNil(before)
    app.buttons["skills"].tap()
    XCTAssertTrue(
      app.buttons["back"].appears()
    )
    XCTAssertEqual(app.arenaMiddle, before)
  }

  /// Pinching out zooms the arena in.
  @MainActor
  func testZooms() {
    let app = App.show(.battle)
    XCTAssertEqual(app.arenaZoom, 1)
    app.arena.pinch(
      withScale: 2, velocity: 1
    )
    XCTAssertGreaterThan(
      app.arenaZoom ?? 0, 1
    )
  }
}
