@testable import Novarena
import RuleSteward
import XCTest

/// What the screens say of reactions
/// (0.0.94).
@MainActor
final class ReactionSaysTests: XCTestCase {
  /// Isolde is asked with her
  /// counterspell's own price; Gerald,
  /// with none, nothing.
  func testCounterAsk() {
    let battle = Battle(
      party: [.isolde, .gerald],
      foes: [.rosie]
    )
    XCTAssertEqual(
      battle.units[0].counterAsk,
      "Counter it, for 50 mana?"
    )
    XCTAssertEqual(
      battle.units[1].counterAsk, ""
    )
  }
}
