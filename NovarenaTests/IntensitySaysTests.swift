@testable import Novarena
import RuleSteward
import XCTest

/// The battle info's intensity: one
/// number, or the rounds and the skills
/// apart once a skill has moved it.
final class IntensitySaysTests: XCTestCase {
  /// Unmoved, just the percent.
  func testUnmoved() {
    XCTAssertEqual(
      Intensity(rounds: 92).says, "92%"
    )
  }

  /// Raised or lowered, both parts.
  func testMoved() {
    XCTAssertEqual(
      Intensity(rounds: 94, skills: 4).says,
      "98% (rounds 94, skills +4)"
    )
    XCTAssertEqual(
      Intensity(rounds: 94, skills: -4).says,
      "90% (rounds 94, skills -4)"
    )
  }
}
