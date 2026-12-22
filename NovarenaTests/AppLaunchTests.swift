@testable import Novarena
import XCTest

final class AppLaunchTests: XCTestCase {
  func testNormalLaunch() {
    let normal = AppLaunch(arguments: [])
    XCTAssertFalse(normal.isUITesting)
    XCTAssertEqual(normal.screen, .title)
  }

  func testUITestsPickAScreen() {
    let shown = AppLaunch(arguments: [
      "-uiTesting", "-showScreen", "home",
    ])
    XCTAssertTrue(shown.isUITesting)
    XCTAssertEqual(shown.screen, .home)
    let unknown = AppLaunch(arguments: [
      "-uiTesting", "-showScreen", "nope",
    ])
    XCTAssertEqual(unknown.screen, .home)
  }

  /// The hidden screen buttons only in UI
  /// tests that ask for them.
  func testJumps() {
    XCTAssertFalse(
      AppLaunch(arguments: [
        "-uiTesting",
      ]).jumpable
    )
    XCTAssertTrue(
      AppLaunch(arguments: [
        "-uiTesting", "-screenJumps",
      ]).jumpable
    )
    XCTAssertFalse(
      AppLaunch(arguments: [
        "-screenJumps",
      ]).jumpable
    )
  }

  /// The screen over the title only in UI
  /// tests that ask for it.
  func testOverHome() {
    XCTAssertFalse(
      AppLaunch(arguments: [
        "-uiTesting",
      ]).overHome
    )
    XCTAssertTrue(
      AppLaunch(arguments: [
        "-uiTesting", "-overHome",
      ]).overHome
    )
    XCTAssertFalse(
      AppLaunch(arguments: [
        "-overHome",
      ]).overHome
    )
  }

  /// UI tests get an emptied settings
  /// suite; the app, the phone's.
  func testDefaults() {
    let normal = AppLaunch(arguments: [])
    XCTAssertEqual(
      normal.defaults, .standard
    )
    let first = AppLaunch(arguments: [
      "-uiTesting",
    ])
    first.defaults.set(
      false, forKey: Settings.endsKey
    )
    let next = AppLaunch(arguments: [
      "-uiTesting",
    ])
    XCTAssertNil(
      next.defaults.object(
        forKey: Settings.endsKey
      )
    )
  }

  /// A jump empties UI tests' settings,
  /// as a launch does.
  func testReset() {
    let launch = AppLaunch(arguments: [
      "-uiTesting",
    ])
    let defaults = launch.defaults
    defaults.set(
      false, forKey: Settings.endsKey
    )
    AppLaunch.reset(defaults)
    XCTAssertNil(
      defaults.object(
        forKey: Settings.endsKey
      )
    )
    XCTAssertTrue(
      Settings(defaults).endsTurns
    )
  }

  /// With `-byHand`, a UI test's battles
  /// are played by hand (auto battle
  /// off); without, auto, the default.
  func testByHand() {
    let hand = AppLaunch(arguments: [
      "-uiTesting", "-byHand",
    ])
    XCTAssertFalse(
      Settings(hand.defaults).autoParty
    )
    let auto = AppLaunch(arguments: [
      "-uiTesting",
    ])
    XCTAssertTrue(
      Settings(auto.defaults).autoParty
    )
  }
}
