@testable import Novarena
import XCTest

/// The battle info's intensity: one
/// number, or the rounds and the skills
/// apart once a skill has moved it.
final class IntensitySaysTests: XCTestCase {
  /// Unmoved, just the percent.
  func testUnmoved() {
    XCTAssertEqual(
      IntensitySays.says(92, shift: 0),
      "92%"
    )
  }

  /// Raised or lowered, both parts.
  func testMoved() {
    XCTAssertEqual(
      IntensitySays.says(98, shift: 4),
      "98% (rounds 94, skills +4)"
    )
    XCTAssertEqual(
      IntensitySays.says(90, shift: -4),
      "90% (rounds 94, skills -4)"
    )
  }
}
