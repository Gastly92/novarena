@testable import RuleSteward
import XCTest

/// Made-up skills and battles for the
/// strip tests.
enum Strips {
  /// A hit across the arena, stronger
  /// than `hunt` on a foe with no hex.
  static let shot = Fixtures.hit(
    "Shot", power: 120
  )

  /// A bonus hit that dispels.
  static func unweave(
    _ strip: Strip,
    _ name: String
  ) -> Ability {
    Ability(
      name,
      power: 100,
      kind: .crush,
      discipline: .unarmed,
      bonus: Bonus(name),
      reach: Fixtures.far,
      strips: strip
    )
  }

  /// A bonus heal that cleanses.
  static func cleanse(
    _ strip: Strip,
    _ name: String
  ) -> Ability {
    Ability(
      name,
      power: 30,
      kind: .mend,
      discipline: .unarmed,
      bonus: Bonus(name),
      reach: Fixtures.far,
      strips: strip
    )
  }

  /// A hit that does half more to the
  /// hexed.
  static let hunt = Ability(
    "Hunt",
    power: 100,
    kind: .crush,
    discipline: .unarmed,
    reach: Fixtures.far,
    preys: Prey(on: .hex, percent: 50)
  )

  /// Everything above, in order: the
  /// shot, a dispel of one and of all,
  /// a cleanse of one and of all, the
  /// hunt.
  static let all = [
    shot,
    unweave(.newest, "Unweave"),
    unweave(.all, "Unravel"),
    cleanse(.newest, "Cleanse"),
    cleanse(.all, "Purge"),
    hunt,
  ]

  /// `statuses` as a unit has them, at
  /// their full turns, oldest first.
  static func on(
    _ statuses: [Status]
  ) -> [Afflicted] {
    statuses.map {
      Afflicted(status: $0, turns: $0.turns)
    }
  }

  /// A (quick, with `abilities`) and
  /// ally E against B (with `hide`) and
  /// any `more` foes, together.
  static func battle(
    _ abilities: [Ability] = all,
    hide: Int = 1000,
    more: [Unit] = []
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          abilities: abilities
        ),
        Fixtures.unit("E", speed: 60),
      ],
      foes: [
        Fixtures.unit(
          "B", speed: 50, hide: hide
        ),
      ] + more,
      places: Fixtures.together(
        3 + more.count
      )
    )
  }
}

/// Taking statuses off (0.0.92): a hit
/// dispels a foe's enchantments and
/// stances, a heal cleanses an ally of
/// hexes and conditions.
final class StripTests: XCTestCase {
  /// A dispel takes the newest
  /// enchantment or stance off a foe it
  /// wears, never a condition; the
  /// forecast says which. One that
  /// takes all takes the rest.
  func testDispels() throws {
    var fight = Strips.battle()
    fight.units[2].statuses = Strips.on(
      [.shrouded, .focused, .burning]
    )
    let strike = try fight
      .forecast(1, on: 2).strike
    XCTAssertEqual(
      strike?.strips, [.focused]
    )
    try fight.use(1, on: 2)
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  B's Hide -69 (931)",
        "  B loses Focused",
      ]
    )
    try fight.use(2, on: 2)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B loses Shrouded"
    )
    XCTAssertEqual(
      fight.units[2].statuses.map(\.status),
      [.burning]
    )
  }

  /// One that takes all says each,
  /// newest first.
  func testDispelsAll() throws {
    var fight = Strips.battle()
    fight.units[2].statuses = Strips.on(
      [.shrouded, .focused]
    )
    let strike = try fight
      .forecast(2, on: 2).strike
    XCTAssertEqual(
      strike?.strips, [.focused, .shrouded]
    )
    try fight.use(2, on: 2)
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  B loses Focused",
        "  B loses Shrouded",
      ]
    )
  }

  /// A dispel needs its hit to wear a
  /// layer: soaked by a ward, it takes
  /// nothing off; nor off a foe it
  /// knocks out.
  func testDispelNeedsAHit() throws {
    var fight = Strips.battle()
    fight.units[2].statuses = Strips.on(
      [.shrouded]
    )
    fight.units[2].wards = 1
    let strike = try fight
      .forecast(1, on: 2).strike
    XCTAssertEqual(strike?.strips, [])
    try fight.use(1, on: 2)
    XCTAssertEqual(
      fight.units[2].statuses.map(\.status),
      [.shrouded]
    )
    var bare = Strips.battle(hide: 0)
    bare.units[2].statuses = Strips.on(
      [.shrouded]
    )
    try bare.use(1, on: 2)
    XCTAssertEqual(
      Fixtures.lines(bare).last,
      "The party wins"
    )
    XCTAssertFalse(
      Fixtures.lines(bare)
        .contains("  B loses Shrouded")
    )
  }

  /// A cleanse takes the newest hex or
  /// condition off an ally, who needs
  /// nothing mended to be its target,
  /// never an enchantment; one that
  /// takes all takes the rest. With
  /// nothing to mend or take off, it
  /// has no target.
  func testCleanses() throws {
    var fight = Strips.battle()
    fight.units[1].statuses = Strips.on(
      [.burning, .condemned, .shrouded]
    )
    let strike = try fight
      .forecast(3, on: 1).strike
    XCTAssertEqual(
      strike?.strips, [.condemned]
    )
    XCTAssertEqual(strike?.gains, [])
    try fight.use(3, on: 1)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  E loses Condemned"
    )
    try fight.use(4, on: 1)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  E loses Burning"
    )
    XCTAssertEqual(
      fight.units[1].statuses.map(\.status),
      [.shrouded]
    )
    Fixtures.expect(.badTarget) {
      _ = try fight.forecast(3, on: 1)
    }
    Fixtures.expect(.badTarget) {
      _ = try fight.forecast(3, on: 2)
    }
  }

  /// A cleanse on the unit itself mends
  /// and takes off at once; the
  /// forecast says both.
  func testCleansesItself() throws {
    var fight = Strips.battle()
    fight.units[0].layers = [900]
    fight.units[0].statuses = Strips.on(
      [.burning]
    )
    let strike = try fight
      .forecast(3, on: 0).strike
    XCTAssertEqual(
      strike?.strips, [.burning]
    )
    XCTAssertEqual(
      strike?.gains,
      [Gain(layer: 0, gained: 30, now: 930)]
    )
  }

  /// Cleansing Stunned takes the status
  /// off, not the wait already served,
  /// and the unit still can't be
  /// stunned again before it acts.
  func testCleansedStun() throws {
    var fight = Strips.battle()
    fight.afflict(
      1, with: .stunned, through: 0
    )
    let next = fight.units[1].nextTurn
    try fight.use(3, on: 1)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  E loses Stunned"
    )
    XCTAssertEqual(
      fight.units[1].nextTurn, next
    )
    fight.afflict(
      1, with: .stunned, through: 0
    )
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  E can't be Stunned again yet"
    )
    XCTAssertEqual(
      fight.units[1].nextTurn, next
    )
  }

  /// A hit that preys on hexes does no
  /// more to a foe with only a
  /// condition (92); half more to one
  /// Condemned, who takes a quarter
  /// more besides (92, 138, 172), said
  /// in the log.
  func testPreys() throws {
    var plain = Strips.battle()
    plain.units[2].statuses = Strips.on(
      [.burning]
    )
    try plain.use(5, on: 2)
    XCTAssertEqual(
      Fixtures.lines(plain).last,
      "  B's Hide -92 (908)"
    )
    var fight = Strips.battle()
    fight.units[2].statuses = Strips.on(
      [.condemned]
    )
    try fight.use(5, on: 2)
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  B is Condemned: +50%",
        "  B's Hide -172 (828)",
      ]
    )
  }

  /// The units that have them (0.0.92):
  /// Isolde's Ice Shard takes Shrouded
  /// off Axiom, Maren's Grace takes
  /// Burning off Isolde, and Gerald's
  /// Judgement Thrust preys on hexes.
  func testUnits() throws {
    var fight = Battle(
      party: [.isolde, .maren],
      foes: [.axiom],
      places: Fixtures.together(3)
    )
    fight.units[2].statuses = Strips.on(
      [.shrouded]
    )
    fight.units[0].statuses = Strips.on(
      [.burning]
    )
    fight.units[0].nextTurn = 0
    fight.units[1].nextTurn = 1
    XCTAssertEqual(
      try fight.forecast(2, on: 2)
        .strike?.strips,
      [.shrouded]
    )
    try fight.act(Turn())
    XCTAssertEqual(
      try fight.forecast(2, on: 0)
        .strike?.strips,
      [.burning]
    )
    XCTAssertEqual(
      Unit.gerald.abilities[1].preys,
      Prey(on: .hex, percent: 25)
    )
  }
}
