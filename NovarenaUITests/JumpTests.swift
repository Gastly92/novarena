import XCTest

/// A jump opens a screen afresh, within
/// the same launch, whatever was done on
/// the one before (`ScreenHost`,
/// `AppLaunch.reset`). Strict: a jump
/// that fails, fails here (`app.jump`),
/// with no launch in its place.
final class JumpTests: XCTestCase {
  /// A setting turned off is back on
  /// after a jump to the same screen.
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
    app.jump(to: .settings)
    XCTAssertTrue(ends.appears())
    XCTAssertEqual(
      ends.value as? String, "1"
    )
  }

  /// A battle left with its skills open
  /// starts again at the commands after
  /// a jump to the same screen: the
  /// fight is a new one, not the one
  /// left.
  @MainActor
  func testJumpStartsANewFight() {
    let app = App.show(.battle)
    app.buttons["skills"].tap()
    let skill = app.buttons["data-ability-0"]
    XCTAssertTrue(skill.appears())
    app.jump(to: .battle)
    XCTAssertTrue(
      app.buttons["skills"].appears()
    )
    XCTAssertTrue(app.buttons["move"].exists)
    XCTAssertFalse(skill.exists)
    XCTAssertFalse(
      app.buttons["back"].exists
    )
  }
}
