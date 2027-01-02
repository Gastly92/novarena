@testable import RuleSteward
import XCTest

/// How the minds aim a skill at a spot
/// (0.0.95), and a counterspell on one.
final class BlastMindTests: XCTestCase {
  /// A burn on every foe within a metre
  /// of a spot up to 6 m off; a spell.
  private static let bomb = Ability(
    "Bomb",
    power: 100,
    kind: .burn,
    discipline: .unarmed,
    reach: .ranged(600),
    aim: .blast(radius: 100),
    spell: true
  )

  /// A wall across the way to D.
  private static let wall = Wall(
    x: 1100, y: 300, width: 20, height: 200
  )

  /// Reeds under B.
  private static let reeds = Ground(
    x: 850,
    y: 300,
    width: 100,
    height: 100,
    name: "Reeds",
    footing: .plain,
    changes: [.alight]
  )

  /// A (quick, with the bomb, `move` of
  /// movement) at (600, 400); `foes`
  /// placed at `spots`, behind a wall if
  /// `walled`.
  private func battle(
    _ spots: [Point],
    move: Int = 300,
    walled: Bool = false,
    foes: [Unit]? = nil
  ) -> Battle {
    let names = ["B", "C", "D"]
    return Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          move: move,
          abilities: [Self.bomb]
        ),
      ],
      foes: foes ?? spots.indices.map {
        Fixtures.unit(names[$0])
      },
      arena: Arena(
        width: 1500,
        height: 800,
        walls: walled ? [Self.wall] : [],
        grounds: [Self.reeds]
      ),
      places: [Point(x: 600, y: 400)] + spots
    )
  }

  /// B and C a metre and a half apart:
  /// both minds aim between them, and
  /// catch both, rather than at either
  /// (the reeds under B catch, as under
  /// anyone hit); D, behind the wall,
  /// isn't tried.
  func testAimsBetween() throws {
    var fight = battle(
      [
        Point(x: 900, y: 350),
        Point(x: 900, y: 500),
        Point(x: 1300, y: 400),
      ],
      walled: true
    )
    let between = Action(
      0, on: 0, at: Point(x: 900, y: 425)
    )
    XCTAssertEqual(
      fight.plainChoice,
      Turn(action: between)
    )
    XCTAssertEqual(
      fight.choice(by: .tactical)?.action,
      between
    )
    try fight.act(Turn(action: between))
    XCTAssertEqual(
      Fixtures.lines(fight).prefix(7),
      [
        "[50] A",
        "  A: Bomb → the ground",
        "  The blast catches B",
        "  Ground: Reeds → Burning reeds",
        "  B's Hide -115 (885)",
        "  The blast catches C",
        "  C's Hide -115 (885)",
      ]
    )
  }

  /// A foe out of reach: it walks just
  /// into reach and aims as far as it
  /// reaches toward it, catching it.
  func testWalksIntoReach() throws {
    let far = [Point(x: 1300, y: 400)]
    var fight = battle(far)
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(
      turn.before, Point(x: 662, y: 400)
    )
    XCTAssertEqual(
      turn.action?.spot,
      Point(x: 1260, y: 400)
    )
    try fight.act(turn)
    XCTAssertTrue(
      Fixtures.lines(fight).contains(
        "  The blast catches B"
      )
    )
  }

  /// Too slow to get in reach of the
  /// foe itself, it still catches it
  /// with a spot short of it (Dot's
  /// review): from where it stands if
  /// it can, else after its walk; and
  /// walks, without acting, if neither
  /// catches it.
  func testCatchesShortOfIt() throws {
    let stays = try XCTUnwrap(battle(
      [Point(x: 1300, y: 400)], move: 50
    ).plainChoice)
    let here = Action(
      0, on: 0, at: Point(x: 1198, y: 400)
    )
    XCTAssertEqual(stays, Turn(action: here))
    let walks = try XCTUnwrap(battle(
      [Point(x: 1360, y: 400)], move: 50
    ).plainChoice)
    XCTAssertEqual(walks, Turn(
      before: Point(x: 650, y: 400),
      action: Action(
        0, on: 0, at: Point(x: 1248, y: 400)
      )
    ))
    let short = try XCTUnwrap(battle(
      [Point(x: 1450, y: 400)], move: 50
    ).plainChoice)
    XCTAssertEqual(short, Turn(
      before: Point(x: 650, y: 400)
    ))
  }

  /// A foe hidden just behind the wall:
  /// the nearest spot that catches it,
  /// this side of the wall, is in
  /// sight, so it's aimed there.
  func testBesideAWall() throws {
    var fight = battle(
      [Point(x: 1170, y: 400)],
      walled: true
    )
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(
      turn.action,
      Action(
        0, on: 0, at: Point(x: 1032, y: 400)
      )
    )
    try fight.act(turn)
    XCTAssertTrue(
      Fixtures.lines(fight).contains(
        "  The blast catches B"
      )
    )
  }

  /// A counterspell answers a spell
  /// aimed at a spot: nothing lands,
  /// and the reeds under B don't catch.
  func testCountered() throws {
    let mage = Unit(
      "B",
      kind: "test",
      stats: Stats(speed: 100),
      layers: [
        Layer(
          "Hide",
          material: .flesh,
          points: 1000
        ),
      ],
      abilities: [Fixtures.poke],
      pools: [Pool(.mana, maximum: 100)],
      reactions: [.counterspell]
    )
    var fight = battle(
      [Point(x: 900, y: 350)], foes: [mage]
    )
    let action = Action(
      0, on: 0, at: Point(x: 900, y: 350)
    )
    XCTAssertEqual(
      fight.countering(action)?.id, 1
    )
    try fight.use(action)
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] A",
        "  A: Bomb → Reeds",
        "  B counters it",
      ]
    )
    XCTAssertEqual(
      fight.arena.ground(
        at: Point(x: 900, y: 350)
      )?.name,
      "Reeds"
    )
  }
}
