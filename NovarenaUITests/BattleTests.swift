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
  /// skip the rest, to Oswin's turn.
  @MainActor
  func testMovesAndEndsTheTurn() {
    let app = App.show(.battle)
    app.buttons["move"].tap()
    app.spot(x: 450, y: 200).tap()
    let status = app.text("move-status")
    let planned = status.label
    XCTAssertTrue(planned.hasPrefix("Moves"))
    app.buttons["Commit move"].tap()
    app.buttons["Wait"].tap()
    // Ashka's turn, a step at a time:
    // it has begun; next, she moves.
    app.buttons["Next"].tap()
    let step = app.text("data-step")
    XCTAssertTrue(
      step.label.hasPrefix("Ashka moves")
    )
    app.buttons["Skip to your turn"].tap()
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
  /// a move there.
  @MainActor
  func testDragsAMove() {
    let app = App.show(.battle)
    app.buttons["move"].tap()
    let commit = app.buttons["Commit move"]
    XCTAssertFalse(commit.isEnabled)
    let gerald = app.spot(x: 400, y: 200)
    let there = app.spot(x: 510, y: 320)
    gerald.press(
      forDuration: 0.2, thenDragTo: there
    )
    XCTAssertTrue(commit.isEnabled)
  }

  /// With Sword Cut picked and a move
  /// planned, tap Ashka in the arena (at
  /// 867, 333 cm) to plan the strike,
  /// then use it: Gerald walks and hits.
  /// His Pommel Strike is still there;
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
    app.buttons["Wait"].tap()
    app.buttons["Skip to your turn"].tap()
    XCTAssertTrue(isTurn(of: "Oswin", app))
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

  /// Gerald's first turn: pick Lunge, then
  /// tap Kestrel-9, out of reach this
  /// turn: Lunge is planned on it, but
  /// can't be used, and the plan says so.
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

  /// With Mend Wounds picked, tapping
  /// Gerald's portrait plans the heal: his
  /// plate, 7 to 25, in reach; using it
  /// clears the plan.
  @MainActor
  func testHealsByPortrait() {
    let app = App.show(.battleHealing)
    let names = (0..<5).map {
      app.text("data-order-\($0)")
    }
    names.first { $0.label == "Gerald" }?
      .tap()
    let mend = app.text(
      "Plate +18: 7 → 25 of 190"
    )
    XCTAssertTrue(mend.appears())
    let reach = app.text("reach")
    XCTAssertTrue(reach.appears())
    XCTAssertEqual(reach.label, "In reach")
    let use = app.buttons["use-skill"]
    use.tap()
    XCTAssertTrue(
      use.waitForNonExistence(timeout: 5)
    )
  }

  /// A drag that starts off the unit on
  /// turn pans the arena: its middle
  /// moves, and stays put through a tap.
  @MainActor
  func testPans() {
    let app = App.show(.battle)
    let before = app.arenaCentre
    XCTAssertNotNil(before)
    app.pan(right: -200, down: -100)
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

  /// A long press on a unit in the arena
  /// opens its card; Done closes it.
  @MainActor
  func testHoldsAUnit() {
    let app = App.show(.battle)
    app.spot(x: 400, y: 200)
      .press(forDuration: 1)
    let card = app.navigationBars["Unit"]
    XCTAssertTrue(card.appears())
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

  /// With Kestrel-9 picked, the turn
  /// card's Info opens its card.
  @MainActor
  func testOpensACard() {
    let app = App.show(.battleShort)
    app.buttons["info"].tap()
    XCTAssertTrue(
      app.text("data-name-3").appears()
    )
    app.buttons["Done"].tap()
  }

  /// Skills opens the skills; Back
  /// goes back to the commands.
  @MainActor
  func testOpensTheSkills() {
    let app = App.show(.battle)
    app.buttons["skills"].tap()
    let skill = app.buttons["data-ability-0"]
    XCTAssertTrue(skill.appears())
    app.buttons["back"].tap()
    XCTAssertTrue(
      app.buttons["move"].appears()
    )
  }

  /// Status opens the card of the unit
  /// on turn.
  @MainActor
  func testShowsStatus() {
    let app = App.show(.battle)
    app.buttons["status"].tap()
    XCTAssertTrue(
      app.text("data-name-0").appears()
    )
    app.buttons["Done"].tap()
  }

  /// The Log button opens the log.
  @MainActor
  func testOpensTheLog() {
    let app = App.show(.battleMiddle)
    app.buttons["Log"].tap()
    let log = app.navigationBars["Log"]
    XCTAssertTrue(log.appears())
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

  /// Three a side and the commander:
  /// More opens the whole turn order,
  /// Less folds it again.
  @MainActor
  func testOpensTheOrder() {
    let app = App.show(.battleCrowded)
    app.buttons["order-more"].tap()
    let less = app.buttons["order-less"]
    XCTAssertTrue(less.appears())
    less.tap()
    let more = app.buttons["order-more"]
    XCTAssertTrue(more.appears())
  }

  /// The info button opens the battle
  /// info sheet; Done closes it.
  @MainActor
  func testShowsBattleInfo() {
    let app = App.show(.battleMiddle)
    app.buttons["Battle info"].tap()
    let sheet = app.navigationBars[
      "Battle info"
    ]
    XCTAssertTrue(sheet.appears())
    app.buttons["Done"].tap()
    XCTAssertTrue(
      sheet.waitForNonExistence(timeout: 5)
    )
  }

  /// Whether the turn order is titled for
  /// `name`'s turn.
  @MainActor
  private func isTurn(
    of name: String,
    _ app: XCUIApplication
  ) -> Bool {
    let title = app.text("turn-title")
    return title.appears()
      && title.label.contains(name)
  }
}
