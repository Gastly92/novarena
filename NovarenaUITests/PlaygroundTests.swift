import XCTest

final class PlaygroundTests: XCTestCase {
  @MainActor
  func testGerald() {
    let app = App.start()
    app.buttons["Animation playground"].tap()
    let pause = app.switches["Pause"]
    XCTAssertTrue(pause.appears())
    pause.tap()
    let frame = app.sliders["Frame"]
    XCTAssertTrue(frame.isEnabled)
    frame.adjust(
      toNormalizedSliderPosition: 0.25
    )
    app.switches["Red attacks"].tap()
    app.swipeUp()
    app.buttons["Reset"].tap()
    XCTAssertFalse(frame.isEnabled)
  }
}
