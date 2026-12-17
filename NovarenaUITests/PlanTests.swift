import XCTest

/// Planning a turn on the battle screen:
/// skills planned, walked into reach of
/// and backed away from, cancelled or
/// unpicked; foes walked toward.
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
  /// Walk toward greys. Undo forgets
  /// the walk, not Ashka: Walk toward
  /// can go again, and Undo greys; it
  /// plans the walk again, and greys.
  @MainActor
  func testApproaches() {
    let app = App.show(.battleApproaching)
    let status = app.text("move-status")
    XCTAssertTrue(
      status.label.hasPrefix("Moves")
    )
    let close = app.buttons["up-close"]
    XCTAssertFalse(close.isEnabled)
    app.buttons["Undo"].tap()
    XCTAssertTrue(close.isEnabled)
    XCTAssertFalse(
      app.buttons["Undo"].isEnabled
    )
    close.tap()
    XCTAssertFalse(close.isEnabled)
  }

  /// Gerald's second turn, Holy Blade
  /// planned on Ashka out of reach: Get
  /// in reach walks into reach, so the
  /// skill can be used, and greys.
  @MainActor
  func testGetsInReach() {
    let app = App.show(.battleReaching)
    let get = app.buttons["get-in-reach"]
    let use = app.buttons["use-skill"]
    XCTAssertTrue(get.appears())
    XCTAssertTrue(get.isEnabled)
    XCTAssertFalse(use.isEnabled)
    get.tap()
    XCTAssertTrue(use.isEnabled)
    XCTAssertFalse(get.isEnabled)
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
  /// Use greys and the line saying it
  /// reaches goes (from 0.0.54, Use stays
  /// put at the foot).
  @MainActor
  func testCancelsASkill() {
    let app = App.show(.battlePlanned)
    let use = app.buttons["use-skill"]
    let reach = app.text("reach")
    XCTAssertTrue(reach.appears())
    XCTAssertTrue(use.isEnabled)
    app.buttons["Cancel"].tap()
    XCTAssertTrue(
      reach.waitForNonExistence(timeout: 5)
    )
    XCTAssertFalse(use.isEnabled)
  }

  /// Reading another skill's Info keeps
  /// the plan: back from it, Holy Blade
  /// still reaches Ashka, and Use is on.
  @MainActor
  func testInfoKeepsThePlan() {
    let app = App.show(.battlePlanned)
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.appears())
    app.buttons["skill-info-1"].tap()
    XCTAssertTrue(
      app.text("data-info-name").appears()
    )
    XCTAssertTrue(use.isEnabled)
    app.buttons["back"].tap()
    XCTAssertTrue(
      app.buttons["skill-info-1"].appears()
    )
    XCTAssertTrue(use.isEnabled)
    XCTAssertEqual(
      app.text("reach").label, "In reach"
    )
  }

  /// With Holy Blade picked and a move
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
    XCTAssertTrue(
      app.text("reach").appears()
    )
  }

  /// The picker's arrows, on the card
  /// with the skills open: next picks the
  /// nearest unit; next then back comes
  /// back to it; the name opens its card.
  @MainActor
  func testPicksTargets() {
    let app = App.show(.battle)
    app.buttons["skills"].tap()
    XCTAssertTrue(
      app.text("no-target").appears()
    )
    let next = app.buttons["target-next"]
    next.tap()
    let picked = app.buttons["data-picked"]
    XCTAssertTrue(picked.appears())
    let nearest = picked.label
    next.tap()
    XCTAssertNotEqual(picked.label, nearest)
    app.buttons["target-back"].tap()
    XCTAssertEqual(picked.label, nearest)
    picked.tap()
    XCTAssertTrue(
      app.text("sheet-title").appears()
    )
  }
}
