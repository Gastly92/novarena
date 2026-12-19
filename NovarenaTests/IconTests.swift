@testable import Novarena
import RuleSteward
import XCTest

/// The symbols beside layer and pool
/// bars: each kind its own, a plain disc
/// for one without a symbol yet.
final class IconTests: XCTestCase {
  func testMaterials() {
    XCTAssertEqual(
      Material.metal.icon, "shield.fill"
    )
    XCTAssertEqual(
      Material("glass").icon, "circle.fill"
    )
  }

  func testPools() {
    XCTAssertEqual(
      PoolKind.mana.icon, "sparkles"
    )
    XCTAssertEqual(
      PoolKind("x").icon, "circle.fill"
    )
  }
}
