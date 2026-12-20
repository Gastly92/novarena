@testable import RuleSteward
import XCTest

/// Pools that differ (0.0.70): one that
/// rests, and a hit that drains one.
final class DrainTests: XCTestCase {
  /// A hit that drains up to 30 stamina.
  private let sap = Ability(
    "Sap",
    power: 10,
    kind: .crush,
    discipline: .unarmed,
    costs: [.stamina: 60],
    reach: Fixtures.far,
    drain: Drain(.stamina, 30)
  )

  /// A unit called `name` with 100
  /// stamina (10 back a turn, 15 more
  /// rested) unless `pools` says, the
  /// sap, and `hide` points of hide.
  private func unit(
    _ name: String,
    speed: Int,
    hide: Int = 1000,
    pools: [Pool]? = nil
  ) -> Unit {
    let stamina = Pool(
      .stamina,
      maximum: 100,
      refill: 10,
      rest: 15
    )
    return Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: [
        Layer(
          "Hide",
          material: .flesh,
          points: hide
        ),
      ],
      abilities: [sap],
      pools: pools ?? [stamina]
    )
  }

  /// A, quick, against `foe`.
  private func battle(
    _ foe: Unit
  ) -> Battle {
    Battle(
      party: [unit("A", speed: 200)],
      foes: [foe],
      places: Fixtures.guarded
        .dropLast()
    )
  }

  /// A pool gains its refill after a
  /// turn that spent from it, and its
  /// rest too after one that didn't.
  func testRests() throws {
    var fight = battle(unit("B", speed: 50))
    try fight.use(0, on: 1)
    var spender = fight.units[0]
    XCTAssertEqual(spender.pools, [40])
    spender.startTurn()
    XCTAssertEqual(spender.pools, [50])
    spender.startTurn()
    XCTAssertEqual(spender.pools, [75])
  }

  /// A hit that lands takes up to its
  /// drain from the target's pool, said
  /// in the log; what's lost isn't
  /// spent, so the pool still rests.
  func testDrains() throws {
    var fight = battle(unit("B", speed: 50))
    XCTAssertEqual(
      try fight.forecast(0, on: 1)
        .strike?.drains,
      sap.drain
    )
    try fight.use(0, on: 1)
    var struck = fight.units[1]
    XCTAssertEqual(struck.pools, [70])
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B loses 30 stamina"
    )
    struck.startTurn()
    XCTAssertEqual(struck.pools, [95])
    let little = Pool(
      .stamina, maximum: 20, refill: 0
    )
    var low = battle(
      unit("B", speed: 50, pools: [little])
    )
    try low.use(0, on: 1)
    XCTAssertEqual(low.units[1].pools, [0])
    XCTAssertEqual(
      Fixtures.lines(low).last,
      "  B loses 20 stamina"
    )
  }

  /// Nothing to say of a unit with no
  /// such pool, one behind a ward, or
  /// one the hit knocks out.
  func testNothingToDrain() throws {
    var none = battle(
      unit("B", speed: 50, pools: [])
    )
    try none.use(0, on: 1)
    var warded = battle(
      unit("B", speed: 50)
    )
    warded.units[1].wards = 1
    try warded.use(0, on: 1)
    XCTAssertEqual(
      warded.units[1].pools, [100]
    )
    var out = battle(
      unit("B", speed: 50, hide: 5)
    )
    XCTAssertNil(
      try out.forecast(0, on: 1)
        .strike?.drains
    )
    try out.use(0, on: 1)
    XCTAssertEqual(out.units[1].pools, [100])
    for fight in [none, warded, out] {
      XCTAssertFalse(
        Fixtures.lines(fight).contains {
          $0.contains("loses")
        }
      )
    }
  }
}
