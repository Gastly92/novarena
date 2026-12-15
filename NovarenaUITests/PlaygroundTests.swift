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
    let side = app.switches["Red attacks"]
    side.tap()
    app.buttons["playground-motion"].tap()
    let trot = app.buttons["Trot"]
    XCTAssertTrue(trot.appears())
    trot.tap()
    XCTAssertFalse(side.isEnabled)
    app.swipeUp()
    app.buttons["Reset"].tap()
    XCTAssertFalse(frame.isEnabled)
    XCTAssertTrue(side.isEnabled)
  }
}
