import XCTest

/// Taking turns on the battle screen;
/// panning the arena, and opening a
/// unit's card and the log.
final class BattleTests: XCTestCase {
  /// Turn Move on and tap the arena at
  /// (450, 200) cm, half a metre right of
  /// Gerald, to plan a move; commit it,
  /// then wait (end the turn).
  /// Ashka's turn plays a step at a time;
  /// Next through the rest, to Oswin's
  /// turn.
  @MainActor
  func testMovesAndEndsTheTurn() {
    let app = App.show(.battle)
    app.buttons["move"].tap()
    app.spot(x: 450, y: 200).tap()
    let status = app.text("move-status")
    let planned = status.label
    XCTAssertTrue(planned.hasPrefix("Moves"))
    app.buttons["Commit move"].tap()
    // Wait asks which way to face (D4);
    // Wait again ends the turn.
    app.waitTurn()
    // Ashka's turn, a step at a time:
    // it has begun; next, she moves.
    app.buttons["Next"].tap()
    let step = app.text("data-step")
    XCTAssertTrue(
      step.label.hasPrefix("Ashka moves")
    )
    toPartysTurn(app)
    XCTAssertTrue(isTurn(of: "Oswin", app))
  }

  /// On the commander's turn, pick
  /// Restore, tap Oswin's portrait, and
  /// give the order: the commander's turn
  /// is over.
  @MainActor
  func testCommands() {
    let app = App.show(.battleCommanding)
    let title = app.text(
      "Your commander's turn"
    )
    XCTAssertTrue(title.appears())
    app.buttons["order-restore"].tap()
    let names = (0..<5).map {
      app.text("data-order-\($0)")
    }
    names.first { $0.label == "Oswin" }?
      .tap()
    let give = app.buttons["give-order"]
    XCTAssertTrue(give.appears())
    give.tap()
    XCTAssertTrue(
      title.waitForNonExistence(timeout: 5)
    )
  }

  /// The commander can pass instead.
  @MainActor
  func testPasses() {
    let app = App.show(.battleCommanding)
    app.buttons["Pass"].tap()
    let title = app.text(
      "Your commander's turn"
    )
    XCTAssertTrue(
      title.waitForNonExistence(timeout: 5)
    )
  }

  /// Ashka casts near Isolde: counter it,
  /// and the question goes; on another
  /// try, let it through.
  @MainActor
  func testCounters() {
    let answers = [
      "Counter", "Let it through",
    ]
    for answer in answers {
      let app = App.show(.battleCountering)
      let ask = app.text("data-question")
      XCTAssertTrue(ask.appears())
      app.buttons[answer].tap()
      XCTAssertTrue(
        ask.waitForNonExistence(timeout: 5)
      )
    }
  }

  /// Turn Move on (a turn opens with it
  /// off), then drag from Gerald to plan
  /// a move there, near enough that
  /// neither needs a pan (which would
  /// move the first after it was found).
  @MainActor
  func testDragsAMove() {
    let app = App.show(.battle)
    app.buttons["move"].tap()
    let commit = app.buttons["Commit move"]
    XCTAssertFalse(commit.isEnabled)
    let gerald = app.spot(x: 400, y: 200)
    let there = app.spot(x: 470, y: 260)
    gerald.press(
      forDuration: 0.2, thenDragTo: there
    )
    XCTAssertTrue(commit.isEnabled)
  }

  /// With Holy Blade picked and a move
  /// planned, tap Ashka in the arena (at
  /// 867, 333 cm) to plan the strike,
  /// then use it: Gerald walks and hits.
  /// His Hilt of Dawn is still there;
  /// go back and wait instead.
  @MainActor
  func testActsThenEnds() {
    let app = App.show(.battlePlanned)
    app.spot(x: 867, y: 333).tap()
    app.buttons["use-skill"].tap()
    let pommel = app.buttons[
      "data-ability-2"
    ]
    XCTAssertTrue(pommel.appears())
    app.buttons["back"].tap()
    app.waitTurn()
    toPartysTurn(app)
    XCTAssertTrue(isTurn(of: "Oswin", app))
  }

  /// Back from planning a move goes back
  /// to the commands.
  @MainActor
  func testBacksOutOfAMove() {
    let app = App.show(.battleMoving)
    app.buttons["back"].tap()
    XCTAssertTrue(
      app.buttons["move"].appears()
    )
  }

  /// Undo forgets a planned move.
  @MainActor
  func testUndoes() {
    let app = App.show(.battleMoving)
    let commit = app.buttons["Commit move"]
    XCTAssertTrue(commit.isEnabled)
    app.buttons["Undo"].tap()
    XCTAssertFalse(commit.isEnabled)
  }

  /// Gerald's first turn: pick Judgement
  /// Thrust, then tap Kestrel-9, out of
  /// reach this turn: Judgement Thrust is
  /// planned on it, but can't be used, and
  /// the plan says so.
  @MainActor
  func testOutOfReach() {
    let app = App.show(.battleAiming)
    app.buttons["data-ability-1"].tap()
    // Kestrel-9, at (1100, 600) cm, off
    // the screen: the arena pans to it.
    app.spot(x: 1100, y: 600).tap()
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.appears())
    XCTAssertFalse(use.isEnabled)
    let reach = app.text("reach")
    XCTAssertTrue(
      reach.label.hasPrefix(
        "Out of reach this turn"
      )
    )
  }

  /// With Grace picked, tapping
  /// Gerald's portrait plans the heal: his
  /// plate, 841 to 1141, in reach; using it
  /// clears the plan (its line goes).
  @MainActor
  func testHealsByPortrait() {
    let app = App.show(.battleHealing)
    let names = (0..<5).map {
      app.text("data-order-\($0)")
    }
    names.first { $0.label == "Gerald" }?
      .tap()
    let mend = app.text(
      "Plate +300: 841 → 1,141 of 2,860"
    )
    XCTAssertTrue(mend.appears())
    let reach = app.text("reach")
    XCTAssertTrue(reach.appears())
    XCTAssertEqual(reach.label, "In reach")
    app.buttons["use-skill"].tap()
    XCTAssertTrue(
      reach.waitForNonExistence(timeout: 5)
    )
  }

  /// A long press on a unit in the arena
  /// opens its card; Done closes it.
  @MainActor
  func testHoldsAUnit() {
    let app = App.show(.battle)
    app.spot(x: 400, y: 200)
      .press(forDuration: 1)
    let card = app.text("sheet-title")
    XCTAssertTrue(card.appears())
    XCTAssertEqual(card.label, "Unit")
    XCTAssertTrue(
      app.text("data-name-0").exists
    )
    app.buttons["Done"].tap()
    XCTAssertTrue(
      card.waitForNonExistence(timeout: 5)
    )
  }

  /// A long press on a portrait opens
  /// that unit's card.
  @MainActor
  func testHoldsAPortrait() {
    let app = App.show(.battle)
    let names = (0..<5).map {
      app.text("data-order-\($0)")
    }
    names.first { $0.label == "Ashka" }?
      .press(forDuration: 1)
    XCTAssertTrue(
      app.text("data-name-2").appears()
    )
    app.buttons["Done"].tap()
  }

  /// The menu turns the zones on, then
  /// off again; each closes it.
  @MainActor
  func testTurnsTheZonesOnAndOff() {
    let app = App.show(.battleMiddle)
    let menu = app.buttons["menu"]
    menu.tap()
    let zones = app.buttons["zones"]
    XCTAssertTrue(zones.appears())
    XCTAssertEqual(zones.label, "Show zones")
    zones.tap()
    XCTAssertTrue(
      zones.waitForNonExistence(timeout: 5)
    )
    menu.tap()
    XCTAssertTrue(zones.appears())
    XCTAssertEqual(zones.label, "Hide zones")
    zones.tap()
  }

  /// The menu's Log opens the log.
  @MainActor
  func testOpensTheLog() {
    let app = App.show(.battleMiddle)
    app.buttons["menu"].tap()
    app.buttons["Log"].tap()
    let log = app.text("sheet-title")
    XCTAssertTrue(log.appears())
    XCTAssertEqual(log.label, "Log")
    XCTAssertTrue(
      app.text("data-log").firstMatch.exists
    )
    app.buttons["Done"].tap()
  }

  @MainActor
  func testFightsAgain() {
    let app = App.show(.battleEnd)
    app.buttons["Fight again"].tap()
    // A fresh turn opens on its
    // commands.
    let move = app.buttons["move"]
    XCTAssertTrue(move.appears())
  }

  /// Five a side and the commander: More
  /// moves the turn order's row along to
  /// the rest, then back to the start.
  @MainActor
  func testMovesTheOrderAlong() {
    let app = App.show(.battleCrowded)
    let first = app.text("data-order-0")
    XCTAssertTrue(first.appears())
    let more = app.buttons["order-more"]
    for _ in 0..<5 where more.exists {
      more.tap()
    }
    XCTAssertFalse(first.exists)
    app.buttons["order-start"].tap()
    XCTAssertTrue(first.appears())
  }

  /// The menu's Battle info opens the
  /// battle's info; Done closes it. While
  /// it's open, VoiceOver reaches only the
  /// panel: the battle under it, the menu
  /// and all, is hidden.
  @MainActor
  func testShowsBattleInfo() {
    let app = App.show(.battleMiddle)
    app.buttons["menu"].tap()
    app.buttons["Battle info"].tap()
    let sheet = app.text("sheet-title")
    XCTAssertTrue(sheet.appears())
    XCTAssertEqual(
      sheet.label, "Battle info"
    )
    let menu = app.buttons["menu"]
    XCTAssertFalse(menu.exists)
    app.buttons["Done"].tap()
    XCTAssertTrue(
      sheet.waitForNonExistence(timeout: 5)
    )
    XCTAssertTrue(menu.appears())
  }

  /// Taps Next through the foes' turns,
  /// to the party's (at most 20 steps).
  @MainActor
  private func toPartysTurn(
    _ app: XCUIApplication
  ) {
    let next = app.buttons["Next"]
    for _ in 0..<20 where next.exists {
      next.tap()
    }
  }

  /// Whether it's `name`'s turn, on its
  /// commands.
  @MainActor
  private func isTurn(
    of name: String,
    _ app: XCUIApplication
  ) -> Bool {
    let actor = app.text("data-actor")
    return actor.appears()
      && actor.label == name
  }
}
