import XCTest

/// Taking turns on the battle screen. The
/// log is at the bottom, off screen, so
/// its rows don't exist to check;
/// `FightTests` checks the log instead.
final class BattleTests: XCTestCase {
  /// Turn Move on and tap the arena at
  /// (450, 200) cm, half a metre right of
  /// Gerald, to plan a move; commit it,
  /// then end the turn.
  /// Ashka's turn plays a step at a time;
  /// skip the rest, to Oswin's turn.
  @MainActor
  func testMovesAndEndsTheTurn() {
    let app = App.show(.battle)
    app.buttons["move"].tap()
    tap(app, x: 0.3, y: 0.25)
    let status = app.text("move-status")
    let planned = status.label
    XCTAssertTrue(planned.hasPrefix("Moves"))
    app.buttons["Commit move"].tap()
    app.buttons["End turn"].tap()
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
    spot(app, x: 0.2667, y: 0.25)
      .press(
        forDuration: 0.2,
        thenDragTo: spot(
          app, x: 0.34, y: 0.4
        )
      )
    XCTAssertTrue(commit.isEnabled)
  }

  /// With Sword Cut picked and a move
  /// planned, tap Ashka in the arena (at
  /// 867, 333 cm) to plan the strike,
  /// then use it: Gerald walks and hits.
  /// His Pommel Strike is still there;
  /// end the turn instead.
  @MainActor
  func testActsThenEnds() {
    let app = App.show(.battlePlanned)
    tap(app, x: 0.578, y: 0.416)
    app.buttons["use-skill"].tap()
    let pommel = app.buttons[
      "data-ability-2"
    ]
    XCTAssertTrue(pommel.appears())
    app.buttons["End turn"].tap()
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
    // Kestrel-9, at (1100, 600) cm.
    tap(app, x: 0.7333, y: 0.75)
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

  /// With Mend Wounds picked, scroll down
  /// to Gerald's row and tap it: the heal
  /// is planned, its Use button at the
  /// top of the list.
  @MainActor
  func testHealsFromTheRow() {
    let app = App.show(.battleHealing)
    scrollUp(app)
    let gerald = app.buttons["data-unit-0"]
    XCTAssertTrue(gerald.appears())
    gerald.tap()
    app.collectionViews.firstMatch
      .swipeDown()
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.appears())
  }

  /// The knocked-out section, below the
  /// foes, opens to show who fell.
  @MainActor
  func testOpensTheFallen() {
    let app = App.show(.battleEnd)
    scrollUp(app)
    app.buttons["Knocked out"].tap()
    scrollUp(app)
    // Gerald, the first who fell.
    let gerald = app.text("data-name-0")
    XCTAssertTrue(gerald.appears())
  }

  @MainActor
  func testFightsAgain() {
    let app = App.show(.battleEnd)
    app.buttons["Fight again"].tap()
    // A fresh turn opens on the skills.
    let skill = app.buttons["data-ability-0"]
    XCTAssertTrue(skill.appears())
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

  /// Drags the list (not the arena) up,
  /// held at the end so it doesn't coast:
  /// a coasting list takes the next tap
  /// to stop.
  @MainActor
  private func scrollUp(
    _ app: XCUIApplication
  ) {
    let list = app.collectionViews.firstMatch
    let point = { (down: Double) in
      list.coordinate(
        withNormalizedOffset: CGVector(
          dx: 0.5, dy: down
        )
      )
    }
    point(0.9).press(
      forDuration: 0.1,
      thenDragTo: point(0.2),
      withVelocity: .slow,
      thenHoldForDuration: 0.3
    )
  }

  /// A spot in the arena, as fractions of
  /// its width and height.
  @MainActor
  private func spot(
    _ app: XCUIApplication,
    x: Double,
    y: Double
  ) -> XCUICoordinate {
    app.buttons["arena"].coordinate(
      withNormalizedOffset: CGVector(
        dx: x, dy: y
      )
    )
  }

  /// Taps the arena there.
  @MainActor
  private func tap(
    _ app: XCUIApplication,
    x: Double,
    y: Double
  ) {
    spot(app, x: x, y: y).tap()
  }
}
