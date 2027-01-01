@testable import RuleSteward
import XCTest

/// The tactical mind plans with what a
/// turn does beyond damage (0.0.76):
/// statuses, drains and burning ground.
final class WorthTests: XCTestCase {
  /// A poke that also does something.
  private func poke(
    _ name: String,
    inflicts: Status? = nil,
    push: Int? = nil,
    drain: Drain? = nil
  ) -> Ability {
    Ability(
      name,
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      reach: Fixtures.far,
      inflicts: inflicts,
      push: push,
      drain: drain
    )
  }

  /// Vents from x 500 to 600, across
  /// the arena.
  private let vents = Arena(
    width: 1500,
    height: 800,
    grounds: [
      Ground(
        x: 500,
        y: 0,
        width: 100,
        height: 800,
        name: "Vents",
        footing: .burning(600)
      ),
    ]
  )

  /// A (with `abilities`, staying put)
  /// against B.
  private func duel(
    _ abilities: [Ability]
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A", move: 0, abilities: abilities
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)]
    )
  }

  /// What each status is worth on a foe;
  /// one that helps, nothing.
  func testStatuses() {
    let foe = duel([]).units[1]
    let worths = [
      Status.burning, .shocked, .chilled,
      .stunned, .focused, .shrouded,
      .condemned,
    ]
    .map {
      $0.worth(at: 100, on: foe)
    }
    XCTAssertEqual(
      worths, [300, 200, 100, 150, 0, 0, 200]
    )
    XCTAssertEqual(
      Effect.harm(150, .burn)
        .worth(for: 2, at: 110),
      330
    )
  }

  /// Of two pokes the same, the one that
  /// leaves a status.
  func testPrefersStatus() throws {
    let battle = duel([
      poke("Poke"),
      poke("Brand", inflicts: .burning),
    ])
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(turn.action?.ability, 1)
  }

  /// Of a poke and a hex as the main
  /// action, the hex: it's worth more
  /// than the poke wears off.
  func testPrefersHex() throws {
    let hex = Ability(
      "Condemn",
      power: 0,
      kind: .hex,
      discipline: .unarmed,
      reach: Fixtures.far,
      grants: .condemned
    )
    let battle = duel([poke("Poke"), hex])
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(turn.action?.ability, 1)
  }

  /// A foe with a mana pool.
  private func mage(_ name: String) -> Unit {
    Unit(
      name,
      kind: "test",
      stats: Stats(speed: 50),
      layers: [
        Layer(
          "Hide",
          material: .flesh,
          points: 1000
        ),
      ],
      abilities: [Fixtures.poke],
      pools: [Pool(.mana, maximum: 100)]
    )
  }

  /// A drain counts for what the foe
  /// holds: nothing with no such pool
  /// (B) or an empty one (C), less from
  /// one part full (D) than from a full
  /// one (F), which it picks.
  func testDrains() throws {
    let sap = poke(
      "Sap", drain: Drain(.mana, 20)
    )
    var battle = Battle(
      party: [
        Fixtures.unit(
          "A", move: 0, abilities: [sap]
        ),
      ],
      foes: [
        Fixtures.unit("B", speed: 50),
        mage("C"),
        mage("D"),
        mage("F"),
      ]
    )
    battle.units[2].pools = [0]
    battle.units[3].pools = [10]
    let worths = try (1...4).map { foe in
      var after = battle
      let turn = Turn(
        action: Action(0, on: foe)
      )
      try after.act(turn)
      return battle.worth(
        of: battle.forecast(
          turn, after: after
        ),
        after: after,
        by: battle.units[0]
      )
    }
    XCTAssertEqual(worths, [0, 0, 50, 100])
    XCTAssertEqual(
      battle.tacticalChoice?.action?.target,
      4
    )
  }

  /// A, a hit from knocked out, stands
  /// on the vents with B in reach: it
  /// shoots from the edge of its reach,
  /// off them, not from where it would
  /// burn out; ally E keeps the battle
  /// going either way.
  func testLeavesLethalFire() throws {
    let shot = Fixtures.hit(
      "Shot",
      power: 10,
      reach: .ranged(200)
    )
    let battle = Battle(
      party: [
        Fixtures.unit(
          "A", hide: 100, abilities: [shot]
        ),
        Fixtures.unit("E", speed: 60),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: vents,
      places: [
        Point(x: 550, y: 400),
        Point(x: 100, y: 100),
        Point(x: 700, y: 400),
      ]
    )
    var stays = battle
    try stays.act(
      Turn(action: Action(0, on: 2))
    )
    XCTAssertFalse(stays.units[0].isUp)
    XCTAssertNil(stays.winner)
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    let spot = try XCTUnwrap(turn.before)
    XCTAssertEqual(
      battle.arena.heat(at: spot), 0
    )
  }

  /// B a step from the vents: the shove
  /// that puts it on them, over the same
  /// poke without.
  func testShovesIntoFire() throws {
    let battle = Battle(
      party: [
        Fixtures.unit(
          "A",
          move: 0,
          abilities: [
            poke("Poke"),
            poke("Shove", push: 100),
          ]
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: vents,
      places: [
        Point(x: 300, y: 400),
        Point(x: 450, y: 400),
      ]
    )
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(turn.action?.ability, 1)
  }

  /// Heat lit under a foe counts for,
  /// under an ally or the mover against;
  /// a foe pushed onto it has burned
  /// already, so it adds nothing.
  func testHeat() throws {
    let battle = Battle(
      party: [
        Fixtures.unit("A"),
        Fixtures.unit("E", speed: 60),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: vents,
      places: [
        Point(x: 300, y: 400),
        Point(x: 300, y: 200),
        Point(x: 900, y: 400),
      ]
    )
    let turn = Turn(action: Action(0, on: 2))
    let forecast = try battle.forecast(turn)
    let worth = { (after: Battle) in
      battle.worth(
        of: forecast,
        after: after,
        by: battle.units[0]
      )
    }
    let worths = battle.units.map { unit in
      var after = battle
      after.arena.grounds = [
        Ground(
          x: unit.place.x - 50,
          y: unit.place.y - 50,
          width: 100,
          height: 100,
          name: "Vents",
          footing: .burning(600)
        ),
      ]
      return worth(after)
    }
    // 600, at round 2's 93%.
    XCTAssertEqual(worths, [-558, -558, 558])
    var pushed = battle
    pushed.units[2].place = Point(
      x: 550, y: 400
    )
    XCTAssertEqual(worth(pushed), 0)
  }
}
