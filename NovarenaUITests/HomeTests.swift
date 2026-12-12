import XCTest

final class HomeTests: XCTestCase {
  @MainActor
  func testShowsTheName() {
    let app = App.start()
    let name = app.text("Novarena")
    XCTAssertTrue(name.appears())
  }

  /// Fight opens the battle; Leave asks
  /// first, mid fight, then goes back
  /// home.
  @MainActor
  func testOpensTheBattle() {
    let app = App.start()
    let fight = app.buttons["Fight"]
    fight.tap()
    let leave = app.buttons["leave"]
    XCTAssertTrue(leave.appears())
    leave.tap()
    app.buttons["confirm-leave"].tap()
    XCTAssertTrue(fight.appears())
  }

  /// Leave, mid fight, asks first: Stay
  /// goes back to the fight. Once it's
  /// over, Leave asks nothing. Launched
  /// afresh: the hidden screen buttons
  /// cover Leave.
  @MainActor
  func testAsksBeforeLeaving() {
    let app = App.start(screen: .battle)
    let leave = app.buttons["leave"]
    leave.tap()
    let title = app.text("leave-title")
    XCTAssertTrue(title.appears())
    XCTAssertFalse(leave.exists)
    app.buttons["stay"].tap()
    XCTAssertTrue(leave.appears())
    let over = App.start(screen: .battleEnd)
    over.buttons["leave"].tap()
    XCTAssertFalse(
      over.text("leave-title").exists
    )
  }

  /// Once it's over, Leave by the outcome
  /// goes back to where the battle was
  /// opened from: here, the title.
  @MainActor
  func testLeavesOnceOver() {
    let app = App.start(
      screen: .battleEnd,
      arguments: ["-overHome"]
    )
    let leave = app.buttons["leave-over"]
    leave.tap()
    XCTAssertTrue(
      app.text("Novarena").appears()
    )
    XCTAssertFalse(leave.exists)
  }

  /// Choose who fights: three a side at
  /// random, shuffled; all taken off,
  /// then Ashka and Gerald join the party
  /// and Gerald and Ashka twice the foes
  /// (the first units, in view), so the
  /// turn order (always in view) has
  /// those five.
  @MainActor
  func testChoosesWhoFights() {
    let app = App.start()
    app.buttons["Choose who fights"].tap()
    let shuffle = app.buttons["Shuffle"]
    XCTAssertTrue(shuffle.appears())
    shuffle.tap()
    for side in ["party", "foes"] {
      let first = app.buttons[
        "data-\(side)-0"
      ]
      for _ in 0..<3 {
        first.tap()
      }
    }
    for index in [1, 0] {
      app.buttons["add-party-\(index)"]
        .tap()
    }
    for index in [0, 1, 1] {
      app.buttons["add-foes-\(index)"]
        .tap()
    }
    app.buttons["start-fight"].tap()
    // More seats than fit in a row: open
    // the whole order.
    let more = app.buttons["order-more"]
    XCTAssertTrue(more.appears())
    more.tap()
    let first = app.text("data-order-0")
    XCTAssertTrue(first.appears())
    let names = (0..<5).map {
      app.text("data-order-\($0)").label
    }
    let want = [
      "Ashka", "Ashka", "Ashka",
      "Gerald", "Gerald",
    ]
    XCTAssertEqual(names.sorted(), want)
  }

  /// Settings opens from home; turns
  /// ending by themselves is on, and a tap
  /// on its switch turns it off.
  @MainActor
  func testOpensSettings() {
    let app = App.start()
    app.buttons["Settings"].tap()
    let ends = app.switches[
      "End turns by themselves"
    ]
    XCTAssertTrue(ends.appears())
    let shown = ends.value as? String
    XCTAssertEqual(shown, "1")
    let right = CGVector(dx: 0.95, dy: 0.5)
    let knob = ends.coordinate(
      withNormalizedOffset: right
    )
    knob.tap()
    let off = ends.value as? String
    XCTAssertEqual(off, "0")
  }
}
