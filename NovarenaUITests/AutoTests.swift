import XCTest

/// Auto battle: the party plays itself.
final class AutoTests: XCTestCase {
  /// With auto battle on, Gerald's turn
  /// plays by itself: its first step
  /// shows with no tap. Pause turns the
  /// button to Play, and back.
  @MainActor
  func testPlaysItself() {
    let app = App.show(.battleWatching)
    let step = app.text("data-step")
      .firstMatch
    XCTAssertTrue(step.appears())
    // Pause, then Play again.
    let pause = app.buttons["pause"]
    pause.tap()
    XCTAssertEqual(pause.label, "Play")
    pause.tap()
    XCTAssertEqual(pause.label, "Pause")
  }
}
