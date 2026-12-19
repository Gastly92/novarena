import XCTest

/// Auto battle: the party plays itself.
final class AutoTests: XCTestCase {
  /// With auto battle on, Gerald's turn
  /// plays by itself: its first step
  /// shows with no tap, and there's no
  /// Next. Pause turns the button to Play
  /// and brings Next; Play takes it away.
  /// The speed button moves on a speed,
  /// Fast to Very fast.
  @MainActor
  func testPlaysItself() {
    let app = App.show(.battleWatching)
    let step = app.text("data-step")
      .firstMatch
    XCTAssertTrue(step.appears())
    let next = app.buttons["Next"]
    XCTAssertFalse(next.exists)
    // Pause, then Play again.
    let pause = app.buttons["pause"]
    pause.tap()
    XCTAssertEqual(pause.label, "Play")
    XCTAssertTrue(next.appears())
    pause.tap()
    XCTAssertEqual(pause.label, "Pause")
    XCTAssertTrue(
      next.waitForNonExistence(timeout: 5)
    )
    // Paused, so the battle doesn't
    // play on.
    pause.tap()
    let speed = app.buttons["speed"]
    XCTAssertEqual(speed.label, "Fast")
    speed.tap()
    XCTAssertEqual(
      speed.label, "Very fast"
    )
  }
}
