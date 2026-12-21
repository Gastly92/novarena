@testable import RuleSteward
import XCTest

/// Skills with no target (0.0.72): one
/// aimed around lands on every foe
/// within its reach of the unit.
final class SweepTests: XCTestCase {
  /// A hit on every foe within a metre,
  /// pushing each half a metre; its
  /// splash, wide as the arena, is left
  /// out.
  private let slam = Ability(
    "Slam",
    power: 100,
    kind: .crush,
    discipline: .unarmed,
    reach: .melee(100),
    splash: Splash(
      radius: 2000, percent: 50
    ),
    push: 50,
    aim: .around
  )

  /// A harder hit on one unit, as near.
  private let punch = Fixtures.hit(
    "Punch",
    power: 150,
    reach: .melee(100)
  )

  /// A (quick, with `abilities`) and ally
  /// E beside it; foes B and C (a
  /// bodyguard) within the slam's reach
  /// of A, D far off.
  private func battle(
    _ abilities: [Ability],
    arena: Arena = .open
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          abilities: abilities
        ),
        Fixtures.unit("E"),
      ],
      foes: [
        Fixtures.unit("B"),
        Fixtures.unit(
          "C", passives: [.bodyguard]
        ),
        Fixtures.unit("D"),
      ],
      arena: arena,
      places: [
        Point(x: 300, y: 400),
        Point(x: 200, y: 400),
        Point(x: 400, y: 400),
        Point(x: 300, y: 520),
        Point(x: 800, y: 400),
      ]
    )
  }

  /// Every foe in reach takes it whole
  /// and is pushed, the bodyguard too
  /// (it doesn't step in); the ally and
  /// the foe far off take nothing.
  func testCatchesEveryFoeNear() throws {
    var fight = battle([slam])
    try fight.use(0, on: 0)
    let lost = fight.units.map {
      1000 - $0.layers[0]
    }
    XCTAssertEqual(lost, [0, 0, 92, 92, 0])
    XCTAssertEqual(
      fight.units.map(\.place),
      [
        Point(x: 300, y: 400),
        Point(x: 200, y: 400),
        Point(x: 450, y: 400),
        Point(x: 300, y: 570),
        Point(x: 800, y: 400),
      ]
    )
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] A",
        "  A: Slam → all in reach",
        "  The blast catches B",
        "  B's Hide -92 (908)",
        "  B is pushed to (450, 400)",
        "  The blast catches C",
        "  C's Hide -92 (908)",
        "  C is pushed to (300, 570)",
      ]
    )
  }

  /// Its target is the unit itself: not
  /// a foe, nor a wall. With no foe in
  /// reach, it's out of reach.
  func testAimsAtItself() {
    var fight = battle(
      [slam], arena: .pillars
    )
    Fixtures.expect(.badTarget) {
      try fight.use(0, on: 2)
    }
    let pillar = fight.target(wall: 0)
    Fixtures.expect(.badTarget) {
      try fight.use(0, on: pillar)
    }
    fight.units[0].place = Point(
      x: 300, y: 100
    )
    Fixtures.expect(.outOfReach) {
      try fight.use(0, on: 0)
    }
  }

  /// The forecast's strike is on the
  /// unit itself, losing nothing; each
  /// foe caught is among its splashes.
  func testForecast() throws {
    let fight = battle([slam])
    let forecast = try fight.forecast(
      0, on: 0
    )
    XCTAssertEqual(forecast.strike?.hit, 0)
    XCTAssertEqual(
      forecast.strike?.losses, []
    )
    XCTAssertEqual(
      forecast.splashes.map(\.hit), [2, 3]
    )
    XCTAssertEqual(
      forecast.splashes.map(\.pushed),
      [
        Point(x: 450, y: 400),
        Point(x: 300, y: 570),
      ]
    )
  }

  /// Both minds slam two foes over
  /// punching one (it wears more away),
  /// and punch when only one is near.
  func testMindsCountEveryoneCaught() {
    var fight = battle([punch, slam])
    for mind in Mind.allCases {
      XCTAssertEqual(
        fight.choice(by: mind)?.action,
        Action(1, on: 0)
      )
    }
    fight.units[3].isOut = true
    for mind in Mind.allCases {
      XCTAssertEqual(
        fight.choice(by: mind)?.action,
        Action(0, on: 2)
      )
    }
  }

  /// Too far to catch anyone, both
  /// minds walk in, then slam.
  func testMindsWalkIn() throws {
    var fight = battle([slam])
    fight.units[0].place = Point(
      x: 300, y: 150
    )
    for mind in Mind.allCases {
      let turn = try XCTUnwrap(
        fight.choice(by: mind)
      )
      XCTAssertNotNil(turn.before)
      XCTAssertEqual(
        turn.action, Action(0, on: 0)
      )
      var after = fight
      try after.act(turn)
      XCTAssertLessThan(
        after.units[2].layers[0], 1000
      )
    }
  }

  /// The walk into reach catches the
  /// nearest foe it can this turn, else
  /// (too far off) heads for the nearest;
  /// with no foe up, there's none.
  /// There's no standing off: it has no
  /// target to keep away from.
  func testWalkIntoReach() throws {
    var fight = battle([slam])
    XCTAssertNil(
      fight.standoff(on: 0, with: 0)
    )
    fight.units[0].place = Point(
      x: 300, y: 150
    )
    let near = try XCTUnwrap(
      fight.approach(0, on: 0)
    )
    XCTAssertEqual(
      near.action, Action(0, on: 0)
    )
    var after = fight
    try after.act(near)
    XCTAssertEqual(
      after.units[2].layers[0], 908
    )
    fight.units[0].place = Point(
      x: 1200, y: 700
    )
    let short = try XCTUnwrap(
      fight.approach(0, on: 0)
    )
    XCTAssertNil(short.action)
    XCTAssertNotNil(short.before)
    for id in 2...4 {
      fight.units[id].isOut = true
    }
    XCTAssertEqual(
      fight.advance(
        0, on: 0, by: fight.units[0]
      ),
      Turn()
    )
  }

  /// What the rest of the turn does to
  /// the unit itself isn't the skill's
  /// doing (Dot's review): slamming B
  /// from deadly vents, the strike on A
  /// shows nothing, though A burns out;
  /// and the tactical mind, not counting
  /// that as a knockout, walks off them
  /// to catch C too.
  func testNotItsOwnTurnsEnd() throws {
    let vents = Ground(
      x: 400,
      y: 350,
      width: 100,
      height: 100,
      name: "Vents",
      footing: .burning(5000)
    )
    let fight = Battle(
      party: [
        Fixtures.unit(
          "A", speed: 200, abilities: [slam]
        ),
      ],
      foes: [
        Fixtures.unit("B"),
        Fixtures.unit("C"),
      ],
      arena: Arena(
        width: 1500,
        height: 800,
        grounds: [vents]
      ),
      places: [
        Point(x: 450, y: 400),
        Point(x: 550, y: 400),
        Point(x: 450, y: 700),
      ]
    )
    let seen = try fight.forecast(0, on: 0)
    XCTAssertEqual(seen.winner, .foes)
    XCTAssertEqual(
      seen.strike?.losses, []
    )
    XCTAssertEqual(
      seen.strike?.knocksOut, false
    )
    XCTAssertEqual(
      seen.splashes.map(\.hit), [1]
    )
    let turn = try XCTUnwrap(
      fight.choice(by: .tactical)
    )
    var after = fight
    try after.act(turn)
    XCTAssertTrue(after.units[0].isUp)
    XCTAssertLessThan(
      after.units[2].layers[0], 1000
    )
  }
}
