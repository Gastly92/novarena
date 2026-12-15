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

  /// Opening the skills (which grows the
  /// turn card) and picking one moves the
  /// arena only as far as it must to stay
  /// clear of the card (from 0.0.49 the
  /// skills say more, so the card can
  /// reach it), give or take the probe's
  /// rounding. Then a target
  /// picked by its portrait (the plan,
  /// on the card, grows it more) moves
  /// it only as far as it must to stay
  /// clear of the card; letting the
  /// target go (a tap on the floor), it
  /// stays there (from 0.0.42, it
  /// dropped back).
  @MainActor
  func testHoldsForTheSkills() throws {
    let app = App.show(.battle)
    let before = try XCTUnwrap(
      app.arenaMiddle
    )
    app.buttons["skills"].tap()
    app.buttons["data-ability-0"].tap()
    let opened = min(before, app.arenaLowest)
    XCTAssertEqual(
      try XCTUnwrap(app.arenaMiddle),
      opened,
      accuracy: 1
    )
    let ashka = (0..<5)
      .map { app.text("data-order-\($0)") }
      .first { $0.label == "Ashka" }
    try XCTUnwrap(ashka).tap()
    XCTAssertTrue(
      app.buttons["data-picked"].appears()
    )
    let moved = min(opened, app.arenaLowest)
    XCTAssertEqual(
      try XCTUnwrap(app.arenaMiddle),
      moved,
      accuracy: 1
    )
    app.arenaPoint(across: 0.9, down: 0.9)
      .tap()
    XCTAssertTrue(
      app.text("no-target").appears()
    )
    XCTAssertEqual(
      try XCTUnwrap(app.arenaMiddle),
      moved,
      accuracy: 1
    )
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
