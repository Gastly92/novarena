@testable import RuleSteward
import XCTest

/// Locks (0.0.93): a status stops every
/// payment a unit chooses to make from
/// one pool, through one shared check.
final class LockTests: XCTestCase {
  /// With mana locked: no spell (the
  /// forecast and `canUse` say it can't
  /// be paid for), though the pool is
  /// full; a skill that costs none
  /// still works.
  func testNoSpell() throws {
    var fight = Effects.battle()
    fight.units[0].statuses = Strips.on(
      [Effects.silenced]
    )
    XCTAssertFalse(fight.canUse(1))
    XCTAssertTrue(fight.canUse(0))
    Fixtures.expect(.cantAfford) {
      _ = try fight.forecast(1, on: 1)
    }
    Fixtures.expect(.cantAfford) {
      try fight.use(1, on: 1)
    }
    XCTAssertEqual(
      fight.units[0].amount(in: .mana), 100
    )
    XCTAssertEqual(
      fight.units[0].spendable(in: .mana), 0
    )
    try fight.use(0, on: 1)
  }

  /// With mana locked, no counterspell;
  /// with stamina locked, no dodge.
  func testNoReaction() throws {
    var fight = Effects.battle(
      reactions: [.counterspell, .dodge]
    )
    XCTAssertEqual(
      fight.countering(1, on: 1)?.id, 1
    )
    fight.units[1].statuses = Strips.on(
      [Effects.silenced, Effects.winded]
    )
    XCTAssertNil(fight.countering(1, on: 1))
    try fight.use(0, on: 1)
    XCTAssertFalse(
      Fixtures.lines(fight)
        .contains("  B dodges")
    )
    var free = Effects.battle(
      reactions: [.dodge]
    )
    try free.use(0, on: 1)
    XCTAssertEqual(
      Fixtures.lines(free).last,
      "  B dodges"
    )
  }

  /// What's done to the unit isn't a
  /// payment: a locked pool can still
  /// be drained, and still refills.
  func testDrainsAndRefills() throws {
    let sap = Ability(
      "Sap",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      reach: Fixtures.far,
      drain: Drain(.mana, 30)
    )
    var fight = Effects.battle(more: [sap])
    fight.units[1].statuses = Strips.on(
      [Effects.silenced]
    )
    try fight.act(2, on: 1)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B loses 30 mana"
    )
    fight.units[0].nextTurn = 10_000
    try fight.beginTurn()
    XCTAssertEqual(
      fight.units[1].amount(in: .mana), 80
    )
  }

  /// A root (L1): with movement locked
  /// the unit can't walk, and the plain
  /// mind plans no walk, though its
  /// foe is out of reach.
  func testRoot() throws {
    var fight = Battle(
      party: [Fixtures.unit("A")],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [
        Point(x: 100, y: 400),
        Point(x: 700, y: 400),
      ]
    )
    let walk = Point(x: 200, y: 400)
    XCTAssertEqual(fight.moveLeft, 300)
    fight.units[0].statuses = Strips.on(
      [Effects.rooted]
    )
    XCTAssertEqual(fight.moveLeft, 0)
    Fixtures.expect(.tooFar) {
      try fight.move(to: walk)
    }
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    try fight.act(turn)
    XCTAssertEqual(
      fight.units[0].place,
      Point(x: 100, y: 400)
    )
  }

  /// Shocked locks charge: a machine
  /// can't fire what costs it.
  func testShockedLocksCharge() {
    var fight = Battle(
      party: [.kestrel],
      foes: [Fixtures.unit("B", speed: 50)],
      places: Fixtures.together(2)
    )
    XCTAssertTrue(fight.canUse(1))
    fight.units[0].statuses = Strips.on(
      [.shocked]
    )
    XCTAssertFalse(fight.canUse(1))
    XCTAssertEqual(
      Status.shocked.worth(
        at: 100, on: fight.units[0]
      ),
      300
    )
  }
}
