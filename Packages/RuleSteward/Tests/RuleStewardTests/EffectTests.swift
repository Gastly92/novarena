@testable import RuleSteward
import XCTest

/// Made-up units and statuses for the
/// effects opened up in 0.0.93.
enum Effects {
  /// A spell (in casts) for 10 mana.
  static let spell = Ability(
    "Zap",
    power: 10,
    kind: .shock,
    discipline: .unarmed,
    costs: [.mana: 10],
    reach: Fixtures.far,
    measure: .cast,
    spell: true
  )

  /// A hit that leaves `status`.
  static func sting(
    _ status: Status
  ) -> Ability {
    Ability(
      "Sting",
      power: 100,
      kind: .pierce,
      discipline: .unarmed,
      reach: Fixtures.far,
      inflicts: status
    )
  }

  /// No mana can be spent.
  static let silenced = Status(
    "Silenced",
    effect: .lock(.mana),
    turns: 2
  )

  /// No stamina can be spent.
  static let winded = Status(
    "Winded",
    effect: .lock(.stamina),
    turns: 2
  )

  /// A root: no walking.
  static let rooted = Status(
    "Rooted",
    effect: .lock(.movement),
    turns: 2
  )

  /// A unit with movement, stamina and
  /// mana (100 each, mana refilling 10),
  /// a poke, the spell and `more`.
  static func unit(
    _ name: String,
    speed: Int = 100,
    layers: [Layer]? = nil,
    more: [Ability] = [],
    reactions: [Reaction] = []
  ) -> Unit {
    Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: layers ?? [
        Layer(
          "Hide",
          material: .flesh,
          points: 1000
        ),
      ],
      abilities: [Fixtures.poke, spell]
        + more,
      pools: [
        Pool(.movement, maximum: 300),
        Pool(.stamina, maximum: 100),
        Pool(
          .mana, maximum: 100, refill: 10
        ),
      ],
      reactions: reactions
    )
  }

  /// A (quick, with `more`) against B
  /// (in `layers`, with `reactions`),
  /// together.
  static func battle(
    more: [Ability] = [],
    layers: [Layer]? = nil,
    reactions: [Reaction] = []
  ) -> Battle {
    Battle(
      party: [
        unit("A", speed: 200, more: more),
      ],
      foes: [
        unit(
          "B",
          layers: layers,
          reactions: reactions
        ),
      ],
      places: Fixtures.together(2)
    )
  }
}

/// Effects opened up (0.0.93): damage
/// over time of any kind, a haste, a
/// mend over time and a status with
/// more than one effect.
final class EffectTests: XCTestCase {
  /// Poison lands through flesh and
  /// hurts as each of the unit's turns
  /// ends, by the intensity then, for
  /// three turns.
  func testPoison() throws {
    var fight = Effects.battle(
      more: [Effects.sting(.poisoned)]
    )
    try fight.act(2, on: 1)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B is Poisoned (3 turns)"
    )
    fight.units[0].nextTurn = 10_000
    try fight.act(Turn())
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  B suffers: Poisoned",
        "  B's Hide -93 (815)",
      ]
    )
    try fight.act(Turn())
    try fight.act(Turn())
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B is no longer Poisoned"
    )
  }

  /// Plate stops poison landing; and
  /// poison already in the blood does
  /// nothing to a layer of metal.
  func testPoisonNeedsFlesh() throws {
    let plate = Layer(
      "Plate", material: .metal, points: 500
    )
    var fight = Effects.battle(
      more: [Effects.sting(.poisoned)],
      layers: [plate]
    )
    try fight.act(2, on: 1)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B's Plate stops Poisoned"
    )
    fight.units[1].statuses = Strips.on(
      [.poisoned]
    )
    fight.units[0].nextTurn = 10_000
    try fight.act(Turn())
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  B suffers: Poisoned",
        "  B is immune",
      ]
    )
  }

  /// A tax both ways: Shocked, the wait
  /// is a quarter longer; Fervent (a
  /// haste), a fifth shorter.
  func testTaxAndHaste() throws {
    var plain = Effects.battle()
    var slow = plain
    var quick = plain
    slow.units[0].statuses = Strips.on(
      [.shocked]
    )
    quick.units[0].statuses = Strips.on(
      [.fervent]
    )
    try plain.act(0, on: 1)
    try slow.act(0, on: 1)
    try quick.act(0, on: 1)
    let wait = plain.units[0].nextTurn - 50
    XCTAssertEqual(wait, 45)
    XCTAssertEqual(
      slow.units[0].nextTurn - 50,
      wait * 125 / 100
    )
    XCTAssertEqual(
      quick.units[0].nextTurn - 50,
      wait * 80 / 100
    )
  }

  /// A mend over time mends as each
  /// turn ends, as a heal (not by the
  /// intensity), for its turns.
  func testMend() throws {
    var fight = Effects.battle()
    fight.units[1].nextTurn = 10_000
    fight.units[0].layers = [500]
    fight.units[0].statuses = Strips.on(
      [.bandaged]
    )
    try fight.act(Turn())
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  A recovers: Bandaged",
        "  A's Hide +150 (650)",
      ]
    )
    try fight.act(Turn())
    XCTAssertEqual(
      fight.units[0].layers, [800]
    )
    try fight.act(Turn())
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(3),
      [
        "  A recovers: Bandaged",
        "  A's Hide +150 (950)",
        "  A is no longer Bandaged",
      ]
    )
  }

  /// A status can have more than one
  /// effect: Shocked also locks charge.
  /// What each new effect is worth to
  /// leave on a foe, and to take off.
  func testWorth() {
    let fight = Effects.battle()
    let unit = fight.units[1]
    XCTAssertEqual(
      Status.shocked.effects,
      [.tax(125), .lock(.charge)]
    )
    XCTAssertEqual(
      [
        Status.shocked, Effects.silenced,
        .fervent, .bandaged, .poisoned,
      ]
      .map { $0.worth(at: 100, on: unit) },
      [200, 100, -160, 0, 300]
    )
    XCTAssertEqual(
      [
        Effect.tax(80), .mend(200),
        .lock(.mana), .harm(100, .poison),
      ]
      .map { $0.relief(for: 2, at: 100) },
      [160, 400, 100, 200]
    )
    var shocked = fight
    shocked.units[1].statuses = Strips.on(
      [.shocked, Effects.silenced]
    )
    XCTAssertEqual(
      shocked.relief(
        of: [.shocked, Effects.silenced],
        on: shocked.units[1],
        at: 100
      ),
      300
    )
  }

  /// A status lasts the turns it says,
  /// on itself as on an ally (Dot's
  /// review): a dressing A gives itself
  /// mends on its next three turns,
  /// not this one; a haste shortens
  /// its next two waits (30 to 24),
  /// not this one (45, with the two
  /// bonuses).
  func testLifetimeOnItself() throws {
    let dress = Ability(
      "Dress",
      power: 0,
      kind: .boon,
      discipline: .unarmed,
      bonus: Bonus("dress"),
      grants: .bandaged
    )
    let hurry = Ability(
      "Hurry",
      power: 0,
      kind: .boon,
      discipline: .unarmed,
      bonus: Bonus("hurry"),
      grants: .fervent
    )
    var fight = Effects.battle(
      more: [dress, hurry]
    )
    fight.units[1].nextTurn = 10_000
    fight.units[0].layers = [100]
    var waits: [Int] = []
    let both = [
      Action(2, on: 0), Action(3, on: 0),
    ]
    for turn in 0..<4 {
      let from = fight.units[0].nextTurn
      try fight.act(Turn(
        bonuses: turn == 0 ? both : []
      ))
      waits.append(
        fight.units[0].nextTurn - from
      )
    }
    XCTAssertEqual(waits, [45, 24, 24, 30])
    XCTAssertEqual(
      fight.units[0].layers, [550]
    )
    XCTAssertEqual(
      Fixtures.lines(fight).filter {
        $0.contains("recovers")
      }
      .count,
      3
    )
    XCTAssertEqual(
      fight.units[0].statuses.count, 0
    )
  }

  /// Given by another (not `fresh`), a
  /// haste shortens the unit's next two
  /// waits too; `testMend` has a mend's
  /// three.
  func testLifetimeFromAnother() throws {
    var fight = Effects.battle()
    fight.units[1].nextTurn = 10_000
    fight.units[0].statuses = Strips.on(
      [.fervent]
    )
    var waits: [Int] = []
    for _ in 0..<3 {
      let from = fight.units[0].nextTurn
      try fight.act(Turn())
      waits.append(
        fight.units[0].nextTurn - from
      )
    }
    XCTAssertEqual(waits, [24, 24, 30])
  }
}
