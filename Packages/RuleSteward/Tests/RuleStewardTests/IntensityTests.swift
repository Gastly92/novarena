@testable import RuleSteward
import XCTest

/// Intensity: what the rounds give, what
/// a passive adds, and the minds
/// reckoning with both.
final class IntensityTests: XCTestCase {
  /// Reaches across any arena.
  private let hit = Fixtures.hit(
    "Hit", power: 100
  )

  /// A against B, who is slower, all on
  /// one spot.
  private func duel(
    _ first: Unit,
    hide: Int = 1000
  ) -> Battle {
    Battle(
      party: [first],
      foes: [
        Fixtures.unit(
          "B", speed: 50, hide: hide
        ),
      ],
      places: Fixtures.together(2)
    )
  }

  /// What the plain choice reckons A's
  /// first ability does to B.
  private func reckoned(
    _ battle: Battle
  ) throws -> Int {
    battle.option(
      0,
      toward: battle.units[1],
      by: try battle.ready(),
      ways: Ways()
    ).amount
  }

  /// A unit that stokes adds to the
  /// intensity as each of its turns
  /// ends, for good, on top of the
  /// rounds: later hits land harder.
  func testStokes() throws {
    let stoker = Fixtures.unit(
      "A",
      abilities: [hit],
      passives: [.stokes(2), .bodyguard]
    )
    XCTAssertEqual(stoker.stokes, 2)
    XCTAssertEqual(Unit.gerald.stokes, 0)
    XCTAssertEqual(Unit.ashka.stokes, 2)
    var battle = duel(stoker)
    try battle.act(0, on: 1)
    XCTAssertEqual(
      battle.intensity.skills, 2
    )
    XCTAssertEqual(
      battle.intensity.percent, 95
    )
    try battle.act(0, on: 1)
    XCTAssertEqual(battle.tick, 190)
    XCTAssertEqual(
      battle.intensity.percent, 97
    )
    XCTAssertEqual(
      Fixtures.lines(battle),
      [
        "[100] A",
        "  A: Hit \u{2192} B",
        "  B's Hide -93 (907)",
        "  A stokes: intensity +2 (95%)",
        "[190] A",
        "  A: Hit \u{2192} B",
        "  B's Hide -95 (812)",
        "  A stokes: intensity +2 (97%)",
      ]
    )
  }

  /// A power scales by the rounds and
  /// the skills together, rounded down.
  func testScaled() {
    let hot = Intensity(
      rounds: 94, skills: 4
    )
    XCTAssertEqual(hot.scaled(150), 147)
    XCTAssertEqual(hot.scaled(1), 0)
  }

  /// Knocked out by its own burn as its
  /// turn ends, it stokes nothing.
  func testOutStokesNothing() throws {
    let stoker = Fixtures.unit(
      "A", hide: 100, passives: [.stokes(2)]
    )
    var battle = duel(stoker)
    battle.grant(.burning, to: 0)
    try battle.act(0, on: 1)
    XCTAssertFalse(battle.units[0].isUp)
    XCTAssertEqual(
      battle.intensity.skills, 0
    )
  }

  /// The plain choice reckons a hit as
  /// it would land on its turn: by the
  /// round (93% in round 2) and what's
  /// been stoked, the unit's might and
  /// the target's shelter.
  func testReckonsTheHit() throws {
    var battle = duel(
      Fixtures.unit("A", abilities: [hit])
    )
    XCTAssertEqual(try reckoned(battle), 93)
    battle.intensity.skills = 10
    XCTAssertEqual(try reckoned(battle), 103)
    battle.intensity.skills = 0
    battle.grant(.focused, to: 0)
    XCTAssertEqual(try reckoned(battle), 116)
    battle.grant(.shrouded, to: 1)
    XCTAssertEqual(try reckoned(battle), 87)
  }

  /// A hit that falls just short at 93%
  /// isn't counted as a knockout.
  func testNoKnockoutShort() throws {
    let unit = Fixtures.unit(
      "A", abilities: [hit]
    )
    XCTAssertEqual(
      try reckoned(duel(unit, hide: 95)), 93
    )
    XCTAssertEqual(
      try reckoned(duel(unit, hide: 93)),
      100_000
    )
  }

  /// A steady aim counts where the unit
  /// would shoot from where it stands,
  /// not after a walk.
  func testReckonsSteadyAim() throws {
    let shot = Fixtures.hit(
      "Shot", power: 100, reach: .ranged(100)
    )
    let archer = Fixtures.unit(
      "A",
      abilities: [shot],
      passives: [.steadyAim(50)]
    )
    let foe = Fixtures.unit("B", speed: 50)
    for (gap, amount) in [
      (100, 139), (400, 93),
    ] {
      let battle = Battle(
        party: [archer],
        foes: [foe],
        places: [
          Point(x: 300, y: 400),
          Point(x: 300 + gap, y: 400),
        ]
      )
      XCTAssertEqual(
        try reckoned(battle), amount
      )
    }
  }
}
