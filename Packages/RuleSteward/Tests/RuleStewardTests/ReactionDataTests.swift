@testable import RuleSteward
import XCTest

/// Reactions as data (0.0.94): what one
/// answers, its pool and its cost.
final class ReactionDataTests: XCTestCase {
  /// A unit with pools to react from.
  private func unit(
    _ name: String,
    speed: Int = 100,
    reactions: [Reaction] = []
  ) -> Unit {
    Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: [
        Layer(
          "Hide",
          material: .flesh,
          points: 1000
        ),
      ],
      abilities: [Fixtures.poke, Self.spell],
      pools: [
        Pool(.movement, maximum: 300),
        Pool(.stamina, maximum: 100),
        Pool(.mana, maximum: 100),
      ],
      reactions: reactions
    )
  }

  /// A spell costing 10 mana.
  private static let spell = Ability(
    "Zap",
    power: 10,
    kind: .shock,
    discipline: .unarmed,
    costs: [.mana: 10],
    reach: Fixtures.far,
    spell: true
  )

  /// A reaction is data: its trigger,
  /// pool and cost; a unit's
  /// counterspell is its first that
  /// answers a spell.
  func testAsData() {
    XCTAssertEqual(
      Reaction.dodge,
      Reaction(
        to: .attack, pool: .stamina, cost: 40
      )
    )
    XCTAssertEqual(
      Unit.isolde.reactions,
      [
        Reaction(
          to: .spell(within: 300),
          pool: .mana,
          cost: 50
        ),
      ]
    )
  }

  /// With two counterspells, the first
  /// it can use is the one named and
  /// paid: too far for the first (1 m,
  /// 50 mana) at 2 m, B counters with
  /// the second (30 stamina, 3 m).
  func testCountersWithTheOneItCan() throws {
    let close = Reaction(
      to: .spell(within: 100),
      pool: .mana,
      cost: 50
    )
    let long = Reaction(
      to: .spell(within: 300),
      pool: .stamina,
      cost: 30
    )
    var fight = Battle(
      party: [
        unit("A"),
        unit("B", reactions: [close, long]),
      ],
      foes: [unit("X", speed: 200)],
      places: [
        Point(x: 500, y: 400),
        Point(x: 500, y: 400),
        Point(x: 800, y: 400),
      ]
    )
    let found = try XCTUnwrap(
      fight.countering(1, on: 0)
    )
    XCTAssertEqual(found.id, 1)
    XCTAssertEqual(found.with, long)
    try fight.act(1, on: 0)
    XCTAssertEqual(
      fight.units[1].amount(in: .stamina), 70
    )
    XCTAssertEqual(
      fight.units[1].amount(in: .mana), 100
    )
  }

  /// A reaction counts as spending its
  /// pool (R1): stamina that rests 20
  /// more after an idle turn doesn't
  /// after a dodge (50 left, then 60,
  /// not 80); a cheaper reaction of
  /// one's own costs what it says.
  func testDodgeIsSpending() throws {
    let duck = Reaction(
      to: .attack, pool: .stamina, cost: 30
    )
    let nimble = Unit(
      "A",
      kind: "test",
      stats: Stats(speed: 100),
      layers: [],
      abilities: [Fixtures.poke],
      pools: [
        Pool(
          .stamina,
          maximum: 80,
          refill: 10,
          rest: 20
        ),
      ],
      reactions: [duck]
    )
    var fight = Battle(
      party: [nimble],
      foes: [unit("X", speed: 200)],
      places: Fixtures.together(2)
    )
    try fight.act(0, on: 0)
    XCTAssertEqual(
      fight.units[0].amount(in: .stamina), 50
    )
    fight.units[1].nextTurn = 10_000
    try fight.beginTurn()
    XCTAssertEqual(
      fight.units[0].amount(in: .stamina), 60
    )
  }
}
