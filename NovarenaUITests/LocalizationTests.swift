import ScreenTests
import XCTest

/// Every screen's visible text is
/// translatable (the template's shared
/// `LocalizationCheck`).
final class LocalizationTests: XCTestCase {
  /// Launches on `screen` with `arguments`.
  @MainActor
  private func launch(
    _ screen: ScreenID,
    _ arguments: [String]
  ) -> App {
    App.start(
      screen: screen,
      arguments: arguments
    )
  }

  override func setUp() {
    continueAfterFailure = true
  }

  /// One launch for every screen, jumping
  /// between them; a jump that fails
  /// fails its screen.
  @MainActor
  func testEveryScreen() {
    // Text from the rules package (names,
    // abilities, the log) isn't
    // translated yet; it carries a
    // `data-` identifier.
    LocalizationCheck(
      idPrefixes: ["data-"]
    )
    .run(ScreenID.allCases, launch: launch)
  }
}
