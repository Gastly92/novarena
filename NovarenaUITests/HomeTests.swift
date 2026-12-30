import UIKit
import XCTest

final class HomeTests: XCTestCase {
  @MainActor
  func testReturnsToTitle() {
    let app = App.start(screen: .title)
    let enter = app.buttons["tap to enter"]
    enter.tap()
    XCTAssertTrue(
      app.buttons["Fight"].appears()
    )
    XCTAssertFalse(enter.exists)
    app.buttons["Settings"].tap()
    let toggle = app.switches["Menu music"]
    app.swipeUp()
    XCTAssertTrue(toggle.appears())
    let edge = CGVector(dx: 0.95, dy: 0.5)
    toggle.coordinate(
      withNormalizedOffset: edge
    )
    .tap()
    let off = toggle.value as? String
    XCTAssertEqual(off, "0")
    app.navigationBars.buttons.firstMatch
      .tap()
    XCTAssertTrue(
      app.buttons["Fight"].appears()
    )
    XCTAssertFalse(enter.exists)
    app.buttons["Return to Title"].tap()
    XCTAssertTrue(enter.appears())
    enter.tap()
    XCTAssertTrue(
      app.buttons["Fight"].appears()
    )
  }

  @MainActor
  func testLargeTextMenu() {
    let size = UIContentSizeCategory
      .accessibilityMedium
    let key =
      "-UIPreferredContentSizeCategoryName"
    let app = App.start(
      screen: .home,
      arguments: [key, size.rawValue]
    )
    let back = app.buttons["Return to Title"]
    let fight = app.buttons["Fight"]
    XCTAssertTrue(back.appears())
    XCTAssertEqual(
      fight.frame.midX,
      back.frame.midX,
      accuracy: 1
    )
    back.tap()
    app.buttons["tap to enter"].tap()
    XCTAssertTrue(fight.appears())
    fight.tap()
    XCTAssertTrue(
      app.buttons["begin"].appears()
    )
  }

  @MainActor
  func testShowsTheName() {
    let app = App.start(screen: .title)
    XCTAssertTrue(
      app.buttons["tap to enter"].appears()
    )
    let name = app.text("Novarena")
    XCTAssertTrue(name.appears())
  }

  /// Fight opens the battle on the
  /// matchup; Begin starts it. Leave, in
  /// the menu, asks first, mid fight,
  /// then goes back home.
  @MainActor
  func testOpensTheBattle() {
    let app = App.start()
    let fight = app.buttons["Fight"]
    fight.tap()
    let begin = app.buttons["begin"]
    XCTAssertTrue(begin.appears())
    begin.tap()
    app.buttons["menu"].tap()
    app.buttons["leave"].tap()
    app.buttons["confirm-leave"].tap()
    XCTAssertTrue(fight.appears())
  }

  /// A speed picked in one fight reaches
  /// the next, from the title and from
  /// the picker: each builds its fight
  /// as Fight is tapped (0.0.59's notes).
  @MainActor
  func testKeepsTheSpeed() {
    let app = App.start(
      arguments: ["-byHand"]
    )
    let speed = app.buttons["menu-speed"]
    app.buttons["Fight"].tap()
    open(speed, in: app)
    XCTAssertEqual(speed.label, "Fast")
    speed.tap()
    XCTAssertEqual(speed.label, "Slow")
    leave(app)
    app.buttons["Fight"].tap()
    open(speed, in: app)
    XCTAssertEqual(speed.label, "Slow")
    leave(app)
    app.buttons["Choose who fights"].tap()
    app.buttons["start-fight"].tap()
    open(speed, in: app)
    XCTAssertEqual(speed.label, "Slow")
  }

  /// Begins the battle and opens the menu
  /// with `speed` in it.
  @MainActor
  private func open(
    _ speed: XCUIElement,
    in app: XCUIApplication
  ) {
    app.buttons["begin"].tap()
    app.buttons["menu"].tap()
    XCTAssertTrue(speed.appears())
  }

  /// Leaves the battle from its open
  /// menu, back to where it opened from.
  @MainActor
  private func leave(
    _ app: XCUIApplication
  ) {
    app.buttons["leave"].tap()
    app.buttons["confirm-leave"].tap()
  }

  /// Leave, mid fight, asks first: Stay
  /// goes back to the fight. Once it's
  /// over, Leave asks nothing.
  @MainActor
  func testAsksBeforeLeaving() {
    let app = App.start(screen: .battle)
    let menu = app.buttons["menu"]
    menu.tap()
    app.buttons["leave"].tap()
    let title = app.text("leave-title")
    XCTAssertTrue(title.appears())
    XCTAssertFalse(menu.exists)
    app.buttons["stay"].tap()
    XCTAssertTrue(menu.appears())
    let over = App.start(screen: .battleEnd)
    over.buttons["menu"].tap()
    over.buttons["leave"].tap()
    XCTAssertFalse(
      over.text("leave-title").exists
    )
  }

  /// Once it's over, Leave by the outcome
  /// goes back to where the battle was
  /// opened from: here, the main menu.
  @MainActor
  func testLeavesOnceOver() {
    let app = App.start(
      screen: .battleEnd,
      arguments: ["-overHome"]
    )
    let leave = app.buttons["leave-over"]
    leave.tap()
    let fight = app.buttons["Fight"]
    XCTAssertTrue(fight.appears())
    XCTAssertTrue(fight.isHittable)
    XCTAssertFalse(leave.exists)
  }

  /// Choose who fights: three a side at
  /// random, shuffled; all taken off,
  /// then Rosie and Gerald join the party
  /// and Gerald and Rosie twice the foes
  /// (the first units, in view), so the
  /// turn order (always in view, More
  /// for the rest) has those five.
  @MainActor
  func testChoosesWhoFights() {
    // By hand, so the order holds still.
    let app = App.start(
      arguments: ["-byHand"]
    )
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
    app.buttons["begin"].tap()
    let first = app.text("data-order-0")
    XCTAssertTrue(first.appears())
    // What doesn't fit is a More away.
    var names: [String] = []
    for place in 0..<5 {
      let seat = app.text(
        "data-order-\(place)"
      )
      if !seat.exists {
        app.buttons["order-more"].tap()
      }
      names.append(seat.label)
    }
    let want = [
      "Rosie", "Rosie", "Rosie",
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
