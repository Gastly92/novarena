@testable import RuleSteward
import XCTest

/// The tactical mind plans with what a
/// turn does beyond damage (0.0.76):
/// statuses, drains, burning ground and
/// a stance taken first.
final class WorthTests: XCTestCase {
  /// A poke that also does something.
  private func poke(
    _ name: String,
    inflicts: Status? = nil,
    push: Int? = nil,
    drain: Drain? = nil,
    aim: Aim = .unit
  ) -> Ability {
    Ability(
      name,
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      reach: Fixtures.far,
      inflicts: inflicts,
      push: push,
      drain: drain,
      aim: aim
    )
  }

  /// Hunter's Focus, as a test bonus.
  private let focus = Ability(
    "Focus",
    power: 0,
    kind: .boon,
    discipline: .unarmed,
    bonus: Bonus("focus"),
    grants: .focused
  )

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
    let worths = [
      Status.burning, .shocked, .chilled,
      .stunned, .focused, .shrouded,
    ]
    .map { $0.effect.worth(for: $0.turns) }
    XCTAssertEqual(
      worths, [300, 200, 100, 150, 0, 0]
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

  /// A drain counts on a foe with that
  /// pool (C, mana), not on one without
  /// (B), though B comes first.
  func testDrains() throws {
    let mage = Unit(
      "C",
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
    let sap = poke(
      "Sap", drain: Drain(.mana, 20)
    )
    let battle = Battle(
      party: [
        Fixtures.unit(
          "A", move: 0, abilities: [sap]
        ),
      ],
      foes: [
        Fixtures.unit("B", speed: 50),
        mage,
      ]
    )
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(turn.action?.target, 2)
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

  /// Heat counts for a foe newly on it,
  /// against an ally newly on it, and
  /// against the mover wherever it ends.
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
    let fire = Point(x: 550, y: 400)
    let worths = (0...2).map { id in
      var after = battle
      after.units[id].place = fire
      return battle.worth(
        of: forecast,
        after: after,
        by: battle.units[0]
      )
    }
    XCTAssertEqual(worths, [-600, -600, 600])
  }

  /// With a stance that makes it hit
  /// harder, it takes it first, and the
  /// hit lands a quarter harder; once
  /// focused, it just hits.
  func testOpensWithStance() throws {
    var battle = duel([
      Fixtures.hit("Shot", power: 100),
      focus,
    ])
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(
      turn.opens, [Action(1, on: 0)]
    )
    let plain = try battle.forecast(
      Turn(action: turn.action)
    )
    let primed = try battle.forecast(turn)
    XCTAssertEqual(
      primed.strike?.losses.first?.lost,
      (plain.strike?.losses.first?.lost ?? 0)
        * 125 / 100
    )
    try battle.use(1, on: 0)
    XCTAssertEqual(
      battle.tacticalChoice?.opens, []
    )
  }

  /// A stance before a skill with no
  /// target counts in what it shows.
  func testOpensBeforeSweep() throws {
    let battle = duel([
      poke("Slam", aim: .around),
      focus,
    ])
    let slam = Action(0, on: 0)
    let plain = try battle.forecast(
      Turn(action: slam)
    )
    let primed = try battle.forecast(Turn(
      opens: [Action(1, on: 0)],
      action: slam
    ))
    XCTAssertEqual(
      plain.splashes.first?.losses.first?
        .lost,
      9
    )
    XCTAssertEqual(
      primed.splashes.first?.losses.first?
        .lost,
      11
    )
  }

  /// A bonus that shelters isn't an
  /// opening.
  func testShelterIsNoOpening() {
    let shroud = Ability(
      "Shroud",
      power: 0,
      kind: .boon,
      discipline: .unarmed,
      bonus: Bonus("shroud"),
      grants: .shrouded
    )
    let battle = duel([
      Fixtures.poke, shroud,
    ])
    XCTAssertEqual(
      battle.tacticalChoice?.opens, []
    )
  }
}
