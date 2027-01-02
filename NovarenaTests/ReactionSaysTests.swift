@testable import Novarena
import RuleSteward
import XCTest

/// What the screens say of reactions
/// (0.0.94).
@MainActor
final class ReactionSaysTests: XCTestCase {
  /// A counterspell is asked about at
  /// its own price, from its own pool.
  func testCounterAsk() {
    XCTAssertEqual(
      Reaction.counterspell.counterAsk,
      "Counter it, for 50 mana?"
    )
    let cheap = Reaction(
      to: .spell(within: 300),
      pool: .stamina,
      cost: 30
    )
    XCTAssertEqual(
      cheap.counterAsk,
      "Counter it, for 30 stamina?"
    )
  }
}
