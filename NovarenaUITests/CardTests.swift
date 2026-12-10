import XCTest

/// The turn card's commands: Skills and
/// Back, Status, and the picked unit's
/// Info.
final class CardTests: XCTestCase {
  /// With Kestrel-9 picked, its name in
  /// the target picker opens its card.
  /// Launched afresh: the hidden screen
  /// buttons cover the picker.
  @MainActor
  func testOpensACard() {
    let app = App.start(screen: .battleShort)
    app.buttons["data-picked"].tap()
    XCTAssertTrue(
      app.text("data-name-3").appears()
    )
    app.buttons["Done"].tap()
  }

  /// On a foe's turn, a tap on Gerald's
  /// portrait names him on the card;
  /// Info opens his card.
  @MainActor
  func testPicksOnAFoesTurn() {
    let app = App.show(.battleFoes)
    let names = (0..<5).map {
      app.text("data-order-\($0)")
    }
    names.first { $0.label == "Gerald" }?
      .tap()
    app.buttons["info"].tap()
    XCTAssertTrue(
      app.text("data-name-0").appears()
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
}
