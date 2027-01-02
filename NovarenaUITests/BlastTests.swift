import XCTest

/// Aiming a skill at a spot on the
/// battle screen (0.0.95).
final class BlastTests: XCTestCase {
  /// Rosie's Falling Star, planned on
  /// the empty reeds: tap the ground
  /// beside Gerald (at 760, 330 cm) to
  /// aim it there, still in reach, and
  /// use it: her action is spent.
  @MainActor
  func testAimsAtASpot() {
    let app = App.show(.battleBlasting)
    let reach = app.text("reach")
    XCTAssertEqual(reach.label, "In reach")
    app.spot(x: 760, y: 330).tap()
    XCTAssertEqual(reach.label, "In reach")
    let use = app.buttons["use-skill"]
    XCTAssertTrue(use.exists)
    use.tap()
    XCTAssertFalse(use.exists)
  }
}
