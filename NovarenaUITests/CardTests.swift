import XCTest

/// The turn card's commands: Skills and
/// Back, Status, and the picked unit's
/// card.
final class CardTests: XCTestCase {
  /// With Kestrel-9 picked, its name in
  /// the target picker opens its card.
  @MainActor
  func testOpensACard() {
    let app = App.show(.battleShort)
    app.buttons["data-picked"].tap()
    XCTAssertTrue(
      app.text("data-name-3").appears()
    )
    app.buttons["Done"].tap()
  }

  /// On a foe's turn, a tap on Gerald's
  /// portrait picks him; a tap on him at
  /// the top opens his card.
  @MainActor
  func testPicksOnAFoesTurn() {
    let app = App.show(.battleFoes)
    let names = (0..<5).map {
      app.text("data-order-\($0)")
    }
    names.first { $0.label == "Gerald" }?
      .tap()
    app.buttons["data-picked"].tap()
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
