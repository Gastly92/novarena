@testable import RuleSteward
import XCTest

/// Cones and lines (0.0.96): from the
/// unit using one toward a spot, out to
/// its reach, on every foe in it.
final class ShapeTests: XCTestCase {
  /// A cold breath 3 m out, widening by
  /// half a metre a side for each metre.
  private static let breath = Ability(
    "Breath",
    power: 100,
    kind: .freeze,
    discipline: .unarmed,
    reach: .ranged(300),
    aim: .cone(spread: 50)
  )

  /// A beam 40 cm wide, 6 m long.
  private static let beam = Ability(
    "Beam",
    power: 100,
    kind: .burn,
    discipline: .unarmed,
    reach: .ranged(600),
    aim: .line(width: 40)
  )

  /// A wall across the way to the right
  /// of (1000, 400).
  private static let wall = Wall(
    x: 1000, y: 300, width: 20, height: 200
  )

  /// A (quick, with the breath, the
  /// beam and a poke) at (600, 400);
  /// foes at `spots`, B first.
  private func battle(
    _ spots: [Point],
    walled: Bool = false,
    move: Int = 300
  ) -> Battle {
    let names = ["B", "C", "D", "E"]
    return Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          move: move,
          abilities: [
            Self.breath,
            Self.beam,
            Fixtures.poke,
          ]
        ),
      ],
      foes: spots.indices.map {
        Fixtures.unit(names[$0])
      },
      arena: Arena(
        width: 1500,
        height: 800,
        walls: walled ? [Self.wall] : []
      ),
      places: [Point(x: 600, y: 400)] + spots
    )
  }

  /// `ability` toward `spot`.
  private func aim(
    _ ability: Int,
    _ spot: Point?
  ) -> Action {
    Action(ability, on: 0, at: spot)
  }

  /// Who `ability` toward `spot` would
  /// catch in `fight`, by id, after a
  /// walk to `walk` if any; none if it
  /// can't be used.
  private func caught(
    _ fight: Battle,
    _ ability: Int,
    _ spot: Point,
    after walk: Point? = nil
  ) -> [Int] {
    let turn = Turn(
      before: walk,
      action: aim(ability, spot)
    )
    let seen = try? fight.forecast(turn)
    return seen?.splashes.map(\.hit) ?? []
  }

  /// The breath toward the right: B,
  /// dead ahead, and C, 140 cm to the
  /// side 2 m out (100 and its 40 of
  /// body), are in it; D, a centimetre
  /// further, E, behind A, aren't. Each
  /// takes a hit of its own, as
  /// previewed.
  func testCone() throws {
    var fight = battle([
      Point(x: 800, y: 400),
      Point(x: 800, y: 540),
      Point(x: 800, y: 259),
      Point(x: 500, y: 400),
    ])
    let right = Point(x: 1400, y: 400)
    XCTAssertEqual(
      caught(fight, 0, right), [1, 2]
    )
    try fight.use(aim(0, right))
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] A",
        "  A: Breath → all in its path",
        "  The blast catches B",
        "  B's Hide -115 (885)",
        "  The blast catches C",
        "  C's Hide -115 (885)",
      ]
    )
  }

  /// The breath goes out as far as it
  /// reaches, edge to edge, and not
  /// through a wall.
  func testConeEnds() {
    let right = Point(x: 1400, y: 400)
    let near = battle(
      [Point(x: 940, y: 400)]
    )
    XCTAssertEqual(
      caught(near, 0, right), [1]
    )
    let far = battle([Point(x: 941, y: 400)])
    XCTAssertEqual(caught(far, 0, right), [])
    let spot = [Point(x: 1080, y: 400)]
    let close = Point(x: 780, y: 400)
    XCTAssertEqual(
      caught(
        battle(spot), 0, right, after: close
      ),
      [1]
    )
    let hidden = battle(spot, walled: true)
    XCTAssertEqual(
      caught(hidden, 0, right, after: close),
      []
    )
  }

  /// The beam toward the right: B on it
  /// and C, 59 cm to the side (half its
  /// width and C's 40, less one), are
  /// in it; D, 61 cm off, isn't; E,
  /// past where it ends, 6 m out, is
  /// if its edge is within it.
  func testLine() throws {
    var fight = battle([
      Point(x: 900, y: 400),
      Point(x: 1000, y: 459),
      Point(x: 1000, y: 339),
      Point(x: 1240, y: 400),
    ])
    let right = Point(x: 700, y: 400)
    XCTAssertEqual(
      caught(fight, 1, right), [1, 2, 4]
    )
    try fight.use(aim(1, right))
    XCTAssertEqual(
      Fixtures.lines(fight).prefix(4),
      [
        "[50] A",
        "  A: Beam → all in its path",
        "  The blast catches B",
        "  B's Hide -115 (885)",
      ]
    )
    let past = battle(
      [Point(x: 1261, y: 400)]
    )
    XCTAssertEqual(
      caught(past, 1, right), []
    )
  }

  /// A wall stops the beam: C, behind
  /// it, isn't caught; B, before it,
  /// is. With no wall, both are.
  func testWallStopsALine() {
    let spots = [
      Point(x: 900, y: 400),
      Point(x: 1100, y: 400),
    ]
    let right = Point(x: 1400, y: 400)
    XCTAssertEqual(
      caught(battle(spots), 1, right),
      [1, 2]
    )
    let walled = battle(spots, walled: true)
    XCTAssertEqual(
      caught(walled, 1, right), [1]
    )
    let mover = walled.units[0]
    XCTAssertEqual(
      walled.lineEnd(
        Self.beam,
        along: Point(x: 1, y: 0),
        from: mover.place,
        by: mover
      ),
      Point(x: 999, y: 400)
    )
  }

  /// It needs a way to go and someone
  /// in it: no spot, the spot it stands
  /// on or one outside the arena is no
  /// target; with nobody caught, it's
  /// out of reach.
  func testChecks() {
    let fight = battle(
      [Point(x: 900, y: 400)]
    )
    let bad: [Point?] = [
      nil,
      Point(x: 600, y: 400),
      Point(x: 1600, y: 400),
    ]
    for spot in bad {
      XCTAssertThrowsError(
        try fight.forecast(
          Turn(action: aim(0, spot))
        )
      ) {
        XCTAssertEqual(
          $0 as? Mistake, .badTarget
        )
      }
    }
    XCTAssertThrowsError(
      try fight.forecast(Turn(
        action: aim(0, Point(x: 600, y: 100))
      ))
    ) {
      XCTAssertEqual(
        $0 as? Mistake, .outOfReach
      )
    }
  }

  /// Nobody is caught by a skill that's
  /// neither, with no way to go by, or
  /// by a line of no length.
  func testCatchesNobody() {
    let fight = battle(
      [Point(x: 900, y: 400)]
    )
    let mover = fight.units[0]
    XCTAssertTrue(
      fight.shaped(
        Fixtures.poke,
        toward: Point(x: 900, y: 400),
        from: mover.place,
        by: mover
      )
      .isEmpty
    )
    XCTAssertTrue(
      fight.shaped(
        Self.breath,
        toward: mover.place,
        from: mover.place,
        by: mover
      )
      .isEmpty
    )
    XCTAssertFalse(Battle.inLine(
      fight.units[1],
      of: 40,
      from: mover.place,
      to: mover.place
    ))
  }
}
