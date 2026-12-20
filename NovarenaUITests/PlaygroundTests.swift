import XCTest

final class PlaygroundTests: XCTestCase {
  @MainActor
  func testGerald() {
    let app = App.start()
    app.buttons["Animation playground"].tap()
    let pause = app.switches["Pause"]
    XCTAssertTrue(pause.appears())
    let frame = app.sliders["Frame"]
    XCTAssertFalse(frame.isEnabled)
    pause.tap()
    check(frame, enabled: true)
    frame.adjust(
      toNormalizedSliderPosition: 0.25
    )
    let side = app.switches["Red attacks"]
    side.tap()
    app.buttons["playground-motion"].tap()
    let trot = app.buttons["Trot"]
    XCTAssertTrue(trot.appears())
    trot.tap()
    check(side, enabled: false)
    app.swipeUp()
    app.buttons["Reset"].tap()
    check(frame, enabled: false)
    check(side, enabled: true)
  }

  // A tap can finish before SwiftUI has
  // updated the accessibility tree.
  @MainActor
  private func check(
    _ control: XCUIElement,
    enabled: Bool
  ) {
    XCTAssertTrue(control.wait(
      for: \.isEnabled,
      toEqual: enabled,
      timeout: 5
    ))
  }
}
