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
    app.spot(x: 880, y: 380).tap()
    let back = app.buttons["back-away"]
    XCTAssertTrue(back.isEnabled)
    back.tap()
    XCTAssertFalse(back.isEnabled)
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.exists)
  }

  /// A foe picked with the move open: the
  /// move is planned up close at once, so
  /// up close greys (and in range, no
  /// skill of Gerald's getting Ashka in
  /// reach this turn). Undo forgets the
  /// walk and Ashka both (her row goes,
  /// and Undo greys).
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
    XCTAssertFalse(range.isEnabled)
    app.buttons["Undo"].tap()
    XCTAssertFalse(close.exists)
    XCTAssertFalse(
      app.buttons["Undo"].isEnabled
    )
  }

  /// Gerald's second turn, Ashka near:
  /// back out of the skills (Sword Cut
  /// unpicked) and open the move, tap
  /// her (at 867, 333 cm), then In
  /// range, which can get her in reach
  /// this turn: a move is planned; then
  /// Up close, which plans another.
  @MainActor
  func testInRange() {
    let app = App.show(.battlePlanned)
    app.buttons["back"].tap()
    app.buttons["move"].tap()
    app.spot(x: 867, y: 333).tap()
    let range = app.buttons["in-range"]
    XCTAssertTrue(range.appears())
    XCTAssertTrue(range.isEnabled)
    range.tap()
    let status = app.text("move-status")
    XCTAssertTrue(
      status.label.hasPrefix("Moves")
    )
    let close = app.buttons["up-close"]
    XCTAssertTrue(close.isEnabled)
    close.tap()
    XCTAssertFalse(close.isEnabled)
  }

  /// Tapping the picked skill again unpicks
  /// it, so a tap on Ashka (at 1100, 200
  /// cm, where she starts) with the move
  /// open (Back, then Move) picks her to
  /// walk toward, not to aim at.
  @MainActor
  func testUnpicks() {
    let app = App.show(.battleAiming)
    app.buttons["data-ability-0"].tap()
    app.buttons["back"].tap()
    app.buttons["move"].tap()
    app.spot(x: 1100, y: 200).tap()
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

  /// With Sword Cut picked and a move
  /// planned that puts Ashka in reach, tap
  /// her portrait in the turn order: the
  /// strike is planned, as a tap on her in
  /// the arena would.
  @MainActor
  func testPicksByPortrait() {
    let app = App.show(.battlePlanned)
    let names = (0..<5).map {
      app.text("data-order-\($0)")
    }
    let ashka = names.first {
      $0.label == "Ashka"
    }
    XCTAssertNotNil(ashka)
    ashka?.tap()
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.appears())
  }
}
