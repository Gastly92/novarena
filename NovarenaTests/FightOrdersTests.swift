@testable import ArenaArt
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
  /// its row says what it would mend,
  /// which blinks on his bars alone.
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
      fight.projection(on: 1)?.gains.isEmpty,
      false
    )
    XCTAssertNil(fight.projection(on: 0))
    XCTAssertEqual(
      fight.orderTitle, "Restore Oswin"
    )
    fight.pick(.restore)
    XCTAssertNil(fight.orderTitle)
    XCTAssertNil(fight.ordered)
    XCTAssertNil(fight.orderTarget)
  }

  /// Ward picked and aimed at Gerald: it
  /// soaks his next 3 hits, and says
  /// whose; given, the commander's turn
  /// is over, and the order and the ally
  /// picked are forgotten: the next turn
  /// starts with nothing picked.
  func testWard() {
    let fight = Fight(stage: .commanding)
    fight.pick(.ward)
    fight.select(0)
    XCTAssertEqual(
      fight.orderSays,
      "Soaks Gerald's next 3 hits"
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
    XCTAssertNil(fight.inspected)
  }

  /// Ward aimed at Gerald, then the pick
  /// dropped by a tap on the floor, or
  /// moved to a foe: the order goes with
  /// it, and can't be given.
  func testAimFollowsThePick() {
    let fight = Fight(stage: .commanding)
    fight.pick(.ward)
    fight.select(0)
    fight.tap(Point(x: 750, y: 600))
    XCTAssertNil(fight.picked)
    XCTAssertNil(fight.orderTarget)
    XCTAssertNil(fight.orderTitle)
    fight.select(0)
    fight.select(2)
    XCTAssertNil(fight.orderTarget)
    fight.giveOrder()
    XCTAssertTrue(fight.isCommanding)
    XCTAssertEqual(
      fight.battle.units[0].wards, 0
    )
  }

  /// The commander's next turn, Gerald
  /// warded on its first and so unhurt:
  /// the picker's arrows aim the order
  /// at him all the same, and it says why
  /// it can't go there; the button is
  /// off, and giving it does nothing.
  func testCantGo() {
    let fight = Fight(stage: .warded)
    for _ in 0..<2 {
      fight.skip()
      fight.endTurn()
    }
    XCTAssertTrue(fight.isCommanding)
    fight.pick(.ward)
    fight.pick(0)
    XCTAssertEqual(fight.orderTarget, 0)
    XCTAssertEqual(
      fight.orderSays,
      "Gerald was warded already this battle"
    )
    XCTAssertNil(fight.plannedOrder)
    fight.pick(.restore)
    XCTAssertEqual(fight.orderTarget, 0)
    XCTAssertEqual(
      fight.orderSays,
      "Gerald has nothing to restore"
    )
    fight.giveOrder()
    XCTAssertTrue(fight.isCommanding)
  }

  /// The picker on the commander's turn,
  /// on the card: the allies up, a step
  /// aiming the order picked; an order
  /// picked after an ally aims at it.
  func testPicker() {
    let fight = Fight(stage: .commanding)
    XCTAssertTrue(fight.picksInCard)
    XCTAssertEqual(
      Set(fight.targets), [0, 1]
    )
    fight.pick(.ward)
    fight.step(1)
    XCTAssertEqual(
      fight.orderTarget, fight.targets[0]
    )
    fight.pick(.ward)
    fight.pick(1)
    XCTAssertNil(fight.orderTarget)
    fight.pick(.restore)
    XCTAssertEqual(
      fight.plannedOrder, .restore(1)
    )
  }

  /// An order's tile dims when it can't
  /// go to the ally picked: not Restore
  /// with worn Oswin picked, nor either
  /// with a foe picked; both with Gerald,
  /// warded already and unhurt.
  func testOffers() {
    let fight = Fight(stage: .commanding)
    fight.pick(1)
    XCTAssertTrue(fight.offers(.restore))
    fight.select(2)
    XCTAssertTrue(fight.offers(.restore))
    XCTAssertTrue(fight.offers(.ward))
    let later = Fight(stage: .warded)
    for _ in 0..<2 {
      later.skip()
      later.endTurn()
    }
    later.pick(0)
    XCTAssertFalse(later.offers(.restore))
    XCTAssertFalse(later.offers(.ward))
  }

  /// The ordering stage: Restore aimed at
  /// Oswin, the diamond over him alone.
  func testOrderingStage() {
    let fight = Fight(stage: .ordering)
    XCTAssertEqual(
      fight.plannedOrder, .restore(1)
    )
    XCTAssertEqual(
      fight.drawing.tokens
        .filter(\.targeted).map(\.id),
      [1]
    )
  }

  /// An ally picked on the commander's
  /// turn is centred, by the arrows or a
  /// tap, a pan by hand forgotten
  /// (0.0.54's notes); a foe tapped
  /// isn't.
  func testCentresAlly() throws {
    let fight = Fight(stage: .commanding)
    fight.pan(to: Point(x: 0, y: 0))
    fight.step(1)
    XCTAssertNil(fight.panned)
    let first = try XCTUnwrap(
      fight.motion.shots.last
    )
    let ally = try XCTUnwrap(fight.picked)
    XCTAssertEqual(first.target, ally.place)
    XCTAssertTrue(first.centres)
    fight.select(2)
    XCTAssertEqual(
      fight.motion.shots.last, first
    )
    fight.select(0)
    let gerald = try XCTUnwrap(
      fight.motion.shots.last
    )
    XCTAssertEqual(
      gerald.target,
      fight.battle.units[0].place
    )
    XCTAssertTrue(gerald.centres)
  }
}
