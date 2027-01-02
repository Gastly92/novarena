@testable import RuleSteward
import XCTest

/// Skills aimed at a spot (0.0.95): they
/// land on every foe within their
/// radius of it, and on empty ground.
final class BlastTests: XCTestCase {
  /// A burn on every foe within a metre
  /// of a spot up to 6 m off.
  private static let bomb = Ability(
    "Bomb",
    power: 100,
    kind: .burn,
    discipline: .unarmed,
    reach: .ranged(600),
    aim: .blast(radius: 100)
  )

  /// Reeds round (900, 700).
  private static let reeds = Ground(
    x: 850,
    y: 650,
    width: 100,
    height: 100,
    name: "Reeds",
    footing: .plain,
    changes: [.alight]
  )

  /// A wall across the way to the right
  /// of (1000, 400).
  private static let wall = Wall(
    x: 1100, y: 300, width: 20, height: 200
  )

  /// A (quick, with the bomb and a poke)
  /// at (600, 400) and ally E beside it;
  /// foes B at (900, 400), C (a
  /// bodyguard) 1.5 m below it, D far
  /// off behind the wall.
  private func battle(
    walled: Bool = false,
    move: Int = 300
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          move: move,
          abilities: [
            Self.bomb, Fixtures.poke,
          ]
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
      arena: Arena(
        width: 1500,
        height: 800,
        walls: walled ? [Self.wall] : [],
        grounds: [Self.reeds]
      ),
      places: [
        Point(x: 600, y: 400),
        Point(x: 600, y: 300),
        Point(x: 900, y: 400),
        Point(x: 900, y: 550),
        Point(x: 1300, y: 400),
      ]
    )
  }

  /// A bomb on `spot`.
  private func bomb(
    at spot: Point?
  ) -> Action {
    Action(0, on: 0, at: spot)
  }

  /// Between B and C, it lands on both,
  /// each a hit of its own, whole; no
  /// bodyguard steps in, and D is out
  /// of it. Previewed the same.
  func testLandsOnEveryoneNear() throws {
    var fight = battle()
    let spot = Point(x: 900, y: 475)
    let seen = try fight.forecast(
      Turn(action: bomb(at: spot))
    )
    XCTAssertEqual(
      seen.splashes.map(\.hit), [2, 3]
    )
    XCTAssertEqual(
      seen.strike?.losses, []
    )
    try fight.use(bomb(at: spot))
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] A",
        "  A: Bomb → the ground",
        "  The blast catches B",
        "  B's Hide -115 (885)",
        "  The blast catches C",
        "  C's Hide -115 (885)",
      ]
    )
  }

  /// Just past the radius, edge to
  /// edge, it catches nobody: B's edge
  /// is 40 cm from its middle, so 141
  /// cm off misses and 140 lands.
  func testEdgeToEdge() throws {
    var miss = battle()
    try miss.use(
      bomb(at: Point(x: 759, y: 400))
    )
    XCTAssertEqual(
      miss.units[2].layers, [1000]
    )
    var lands = battle()
    try lands.use(
      bomb(at: Point(x: 760, y: 400))
    )
    XCTAssertEqual(
      lands.units[2].layers, [885]
    )
  }

  /// On empty reeds, it sets them
  /// alight, and is named for them.
  func testEmptyGround() throws {
    var fight = battle()
    let spot = Point(x: 900, y: 700)
    let seen = try fight.forecast(
      Turn(action: bomb(at: spot))
    )
    XCTAssertEqual(seen.splashes, [])
    try fight.use(bomb(at: spot))
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] A",
        "  A: Bomb → Reeds",
        "  Ground: Reeds → Burning reeds",
      ]
    )
    XCTAssertEqual(
      fight.arena.ground(at: spot)?.name,
      "Burning reeds"
    )
  }

  /// It needs a spot, in the arena, in
  /// reach and in sight, and the unit
  /// itself as its target; a skill for
  /// a unit ignores a spot.
  func testChecks() throws {
    let open = battle()
    func try0(
      _ fight: Battle, _ spot: Point?
    ) throws {
      var copy = fight
      try copy.use(bomb(at: spot))
    }
    Fixtures.expect(.badTarget) {
      try try0(open, nil)
    }
    Fixtures.expect(.badTarget) {
      try try0(open, Point(x: 600, y: -50))
    }
    Fixtures.expect(.outOfReach) {
      try try0(open, Point(x: 1201, y: 400))
    }
    try try0(open, Point(x: 1200, y: 400))
    Fixtures.expect(.unseen) {
      try try0(
        battle(walled: true),
        Point(x: 1200, y: 400)
      )
    }
    Fixtures.expect(.badTarget) {
      var copy = open
      try copy.use(Action(
        0, on: 2, at: Point(x: 900, y: 400)
      ))
    }
    var poked = open
    try poked.use(Action(
      1, on: 2, at: Point(x: 900, y: 700)
    ))
    XCTAssertEqual(
      Fixtures.lines(poked),
      [
        "[50] A",
        "  A: Poke → B",
        "  C guards B",
        "  C's Hide -9 (991)",
      ]
    )
  }

  /// The walk into reach of a spot: none
  /// from in reach; straight toward it,
  /// just into reach; as far as it can
  /// go, without the action, if that
  /// isn't far enough; nothing for a
  /// skill it hasn't, or once it can't
  /// move.
  func testApproach() throws {
    let fight = battle()
    let near = Point(x: 900, y: 400)
    XCTAssertEqual(
      fight.approach(0, at: near),
      Turn(action: bomb(at: near))
    )
    let far = Point(x: 1300, y: 400)
    let walk = try XCTUnwrap(
      fight.approach(0, at: far)
    )
    XCTAssertEqual(
      walk.before, Point(x: 702, y: 400)
    )
    XCTAssertEqual(
      walk.action, bomb(at: far)
    )
    var wide = fight
    wide.units[0].place = Point(
      x: 100, y: 400
    )
    let short = wide.approach(
      0, at: Point(x: 1400, y: 400)
    )
    XCTAssertEqual(
      short?.before, Point(x: 400, y: 400)
    )
    XCTAssertNil(short?.action)
    XCTAssertEqual(
      fight.approach(9, at: far), Turn()
    )
    XCTAssertEqual(
      battle(move: 0).approach(0, at: far),
      Turn()
    )
    var over = fight
    for id in 2...4 {
      over.units[id].isOut = true
    }
    XCTAssertNil(over.approach(0, at: near))
  }
}
