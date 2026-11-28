@testable import Novarena
import XCTest

final class ScreenIDTests: XCTestCase {
  /// Stepping from the first screen visits
  /// every screen once, then comes back.
  func testNextVisitsEveryScreen() {
    let all = ScreenID.allCases
    var seen: [ScreenID] = []
    var screen = all[0]
    for _ in all {
      seen.append(screen)
      screen = screen.next
    }
    XCTAssertEqual(seen, all)
    XCTAssertEqual(screen, all[0])
  }
}
