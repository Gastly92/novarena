import XCTest

/// Aiming a cone on the battle screen
/// (0.0.96).
final class ShapeTests: XCTestCase {
  /// Isolde's Frost Breath, planned
  /// toward Wren beside her: its fan is
  /// drawn in the arena; used, nothing
  /// is planned any more (the panel
  /// stays, as her bonus action is
  /// left, with Use off).
  @MainActor
  func testUsesACone() {
    let app = App.show(.battleBreath)
    let reach = app.text("reach")
    XCTAssertEqual(reach.label, "In reach")
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.isEnabled)
    use.tap()
    XCTAssertFalse(use.isEnabled)
  }
}
