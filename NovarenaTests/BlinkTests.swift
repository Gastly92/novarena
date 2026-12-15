@testable import Novarena
import SwiftUI
import XCTest

/// What blinks fades over and over, but
/// holds still for snapshots and UI tests.
@MainActor
final class BlinkTests: XCTestCase {
  /// The fade runs unless held still.
  func testBlink() {
    XCTAssertNotNil(
      Animation.blink(still: false)
    )
    XCTAssertNil(
      Animation.blink(still: true)
    )
  }
}
