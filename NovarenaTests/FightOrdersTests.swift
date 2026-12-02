@testable import Novarena
import RuleSteward
import XCTest

/// The commander's turn as a unit's
/// skills: an order picked, aimed at an
/// ally by a tap, then given.
@MainActor
final class FightOrdersTests: XCTestCase {
  /// Restore picked: worn Oswin can take
  /// it, a foe can't; tapping the foe aims
  /// nothing, tapping Oswin aims it, and
  /// its row says what it would mend.
  /// Picked again, it's unpicked.
  func testRestore() {
    let fight = Fight(stage: .commanding)
    XCTAssertFalse(fight.canOrder(1))
    XCTAssertNil(fight.orderSays)
    fight.pick(.restore)
    XCTAssertEqual(fight.ordered, .restore)
    XCTAssertTrue(fight.canOrder(1))
    XCTAssertFalse(fight.canOrder(2))
    fight.select(2)
    XCTAssertNil(fight.orderTarget)
    fight.giveOrder()
    XCTAssertTrue(fight.isCommanding)
    fight.select(1)
    XCTAssertEqual(
      fight.plannedOrder, .restore(1)
    )
    XCTAssertNotNil(fight.orderSays)
    XCTAssertEqual(
      fight.orderTitle, "Restore Oswin"
    )
    fight.pick(.restore)
    XCTAssertNil(fight.orderTitle)
    XCTAssertNil(fight.ordered)
    XCTAssertNil(fight.orderTarget)
  }

  /// Ward picked and aimed at Gerald: it
  /// soaks his next 3 hits; given, the
  /// commander's turn is over and the
  /// pick is forgotten.
  func testWard() {
    let fight = Fight(stage: .commanding)
    fight.pick(.ward)
    fight.select(0)
    XCTAssertEqual(
      fight.orderSays,
      "Soaks its next 3 hits"
    )
    XCTAssertEqual(
      fight.orderTitle, "Ward Gerald"
    )
    fight.giveOrder()
    XCTAssertFalse(fight.isCommanding)
    XCTAssertEqual(
      fight.battle.units[0].wards, 3
    )
    XCTAssertNil(fight.ordered)
  }

  /// The ordering stage: Restore aimed at
  /// Oswin.
  func testOrderingStage() {
    let fight = Fight(stage: .ordering)
    XCTAssertEqual(
      fight.plannedOrder, .restore(1)
    )
  }
}
