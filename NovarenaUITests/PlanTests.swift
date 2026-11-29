import XCTest

/// Planning a turn on the battle screen:
/// skills planned and backed away from,
/// cancelled or unpicked; foes walked
/// toward.
final class PlanTests: XCTestCase {
  /// Isolde beside Wren: tap Wren in the
  /// arena (at 880, 380 cm) to plan Chill
  /// Touch, then back away: off once at
  /// the edge, the skill still planned.
  @MainActor
  func testBacksAway() {
    let app = App.show(.battleDodging)
    tapArena(app, x: 0.5867, y: 0.475)
    let back = app.buttons["back-away"]
    XCTAssertTrue(back.isEnabled)
    back.tap()
    XCTAssertFalse(back.isEnabled)
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.exists)
  }

  /// A foe picked with the move open: the
  /// move is planned up close at once, so
  /// up close greys (and in range, Ashka
  /// being as far as Gerald goes). Undone,
  /// each plans one again.
  @MainActor
  func testApproaches() {
    let app = App.show(.battleApproaching)
    let status = app.text("move-status")
    XCTAssertTrue(
      status.label.hasPrefix("Moves")
    )
    let close = app.buttons["up-close"]
    let range = app.buttons["in-range"]
    XCTAssertFalse(close.isEnabled)
    let undo = app.buttons["Undo"]
    for button in [close, range] {
      undo.tap()
      XCTAssertTrue(button.isEnabled)
      button.tap()
      XCTAssertTrue(
        status.label.hasPrefix("Moves")
      )
    }
  }

  /// Tapping the picked skill again unpicks
  /// it, so a tap on Ashka (at 1100, 200
  /// cm, where she starts) with the move
  /// open picks her to walk toward, not
  /// to aim at.
  @MainActor
  func testUnpicks() {
    let app = App.show(.battleAiming)
    app.buttons["data-ability-0"].tap()
    app.buttons["Move"].tap()
    tapArena(app, x: 0.7333, y: 0.25)
    let picked = app.text("data-approached")
    XCTAssertTrue(picked.appears())
  }

  /// Cancel forgets a planned skill, so
  /// its Use button goes.
  @MainActor
  func testCancelsASkill() {
    let app = App.show(.battlePlanned)
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.appears())
    app.buttons["Cancel"].tap()
    XCTAssertTrue(
      use.waitForNonExistence(timeout: 5)
    )
  }

  /// Taps the arena there, as fractions of
  /// its width and height.
  @MainActor
  private func tapArena(
    _ app: XCUIApplication,
    x: Double,
    y: Double
  ) {
    let arena = app.buttons["arena"]
    let spot = arena.coordinate(
      withNormalizedOffset: CGVector(
        dx: x, dy: y
      )
    )
    spot.tap()
  }
}
