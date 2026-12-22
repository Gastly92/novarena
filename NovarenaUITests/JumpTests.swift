import ScreenTests
import XCTest

/// A jump opens a screen afresh, within
/// the same launch, whatever was done on
/// the one before (`ScreenHost`,
/// `AppLaunch.reset`). Strict: a jump
/// that failed, with the app launched
/// again instead, fails here (`App.jump`).
final class JumpTests: XCTestCase {
  /// A setting turned off is back on
  /// after a jump to the same screen,
  /// which counts as one more jump.
  @MainActor
  func testJumpStartsAfresh() {
    let app = App.show(.settings)
    let name = "End turns by themselves"
    let ends = app.switches[name]
    XCTAssertTrue(ends.appears())
    let right = CGVector(dx: 0.95, dy: 0.5)
    ends.coordinate(
      withNormalizedOffset: right
    )
    .tap()
    XCTAssertEqual(
      ends.value as? String, "0"
    )
    let again = App.jump(
      to: .settings, in: app
    )
    let fresh = again.switches[name]
    XCTAssertTrue(fresh.appears())
    XCTAssertEqual(
      fresh.value as? String, "1"
    )
  }

  /// A launch isn't taken for a jump:
  /// with the app forgotten, `show`
  /// launches it again, as it does when
  /// a jump fails, and `App.jump` fails.
  @MainActor
  func testLaunchIsNoJump() {
    let app = App.show(.home)
    ScreenJumping.forget()
    XCTExpectFailure("A launch, no jump") {
      let shown = App.jump(
        to: .settings, in: app
      )
      XCTAssertEqual(shown.jumps, 0)
    }
  }
}
