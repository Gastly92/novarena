@testable import RuleSteward
import XCTest

/// Raised ground: climbing on costs its
/// height, large units can't, reach is
/// measured between heights, and ranged
/// skills reach further from above.
final class HeightTests: XCTestCase {
  /// A platform 2 by 2 m at 600-800
  /// across, 300-500 down, a metre up.
  private let platform = Ground(
    x: 600,
    y: 300,
    width: 200,
    height: 200,
    name: "Platform",
    footing: .raised(100)
  )

  /// Its height; none for other ground.
  func testRise() {
    XCTAssertEqual(platform.rise, 100)
    XCTAssertEqual(Fixtures.mud.rise, 0)
    let arena = Arena(
      width: 1500,
      height: 800,
      grounds: [platform]
    )
    XCTAssertEqual(
      arena.rise(at: Point(x: 700, y: 400)),
      100
    )
    XCTAssertEqual(
      arena.rise(at: Point(x: 400, y: 400)),
      0
    )
  }

  /// Getting on costs its height, from
  /// off it: walking on, or over it, or
  /// stopping on its edge; walking about
  /// on it or off it doesn't.
  func testClimb() {
    let point = { Point(x: $0, y: $1) }
    let climb = { (one: Point, two: Point) in
      self.platform.climb(from: one, to: two)
    }
    XCTAssertEqual(
      climb(
        point(400, 400), point(700, 400)
      ),
      100
    )
    XCTAssertEqual(
      climb(
        point(400, 400), point(1000, 400)
      ),
      100
    )
    XCTAssertEqual(
      climb(
        point(400, 400), point(600, 400)
      ),
      100
    )
    XCTAssertEqual(
      climb(
        point(650, 400), point(750, 400)
      ),
      0
    )
    XCTAssertEqual(
      climb(
        point(700, 400), point(1000, 400)
      ),
      0
    )
    XCTAssertEqual(
      climb(
        point(400, 200), point(1000, 200)
      ),
      0
    )
  }

  /// A walk onto it costs its length and
  /// its height.
  func testWalkCost() {
    let arena = Arena(
      width: 1500,
      height: 800,
      grounds: [platform]
    )
    XCTAssertEqual(
      arena.walk(
        from: Point(x: 400, y: 400),
        to: Point(x: 700, y: 400)
      ),
      400
    )
  }

  /// Large and bigger can't climb.
  func testWhoClimbs() {
    XCTAssertTrue(Size.small.climbs)
    XCTAssertTrue(Size.medium.climbs)
    XCTAssertFalse(Size.large.climbs)
    XCTAssertFalse(Size.huge.climbs)
  }

  /// A walk onto the platform costs its
  /// height more, round the grid's way
  /// too; a large unit can't stand on it.
  func testWalkingUp() {
    let upward = Fixtures.field(
      [platform], at: Point(x: 400, y: 400)
    )
    XCTAssertEqual(
      upward.cost(to: Point(x: 650, y: 400)),
      350
    )
    let area = upward.moveArea
    XCTAssertTrue(
      area.contains(Point(x: 600, y: 400))
    )
    XCTAssertFalse(
      area.contains(Point(x: 640, y: 400))
    )
    // Round a wall, along the grid, still
    // paying for the climb.
    let wall = Wall(
      x: 480, y: 300, width: 40, height: 200
    )
    let round = Fixtures.field(
      [platform],
      walls: [wall],
      party: Fixtures.unit("A", move: 600),
      at: Point(x: 400, y: 400)
    )
    XCTAssertGreaterThan(
      round.cost(to: Point(x: 650, y: 400)),
      450
    )
    let big = Fixtures.field(
      [platform],
      party: Fixtures.unit(
        "A", size: .large
      ),
      at: Point(x: 400, y: 400)
    )
    XCTAssertFalse(
      big.fits(
        big.units[0],
        at: Point(x: 700, y: 400)
      )
    )
    XCTAssertTrue(
      big.fits(
        big.units[0],
        at: Point(x: 450, y: 400)
      )
    )
  }

  /// Melee reaches up half a metre as if
  /// on the level; past that, the height
  /// counts. From 1.25 m off, a jab
  /// reaches a foe on flat ground, but not
  /// one a metre up (half a metre counts:
  /// 135 cm, over its 130).
  func testReach() {
    let jab = Fixtures.hit(
      "Jab", power: 10, reach: .melee(50)
    )
    let shot = Fixtures.hit(
      "Shot", power: 10, reach: .ranged(300)
    )
    let fight = Fixtures.field(
      [platform],
      party: Fixtures.unit(
        "A", abilities: [jab, shot]
      ),
      at: Point(x: 495, y: 400),
      end: Point(x: 620, y: 400)
    )
    let mover = fight.units[0]
    let foe = fight.units[1]
    let flat = Fixtures.field(
      [],
      party: Fixtures.unit(
        "A", abilities: [jab, shot]
      ),
      at: Point(x: 495, y: 400),
      end: Point(x: 620, y: 400)
    )
    XCTAssertTrue(
      flat.inRange(
        jab,
        from: mover.place,
        by: mover,
        to: flat.units[1]
      )
    )
    XCTAssertFalse(
      fight.inRange(
        jab,
        from: mover.place,
        by: mover,
        to: foe
      )
    )
  }

  /// A ranged skill from on the platform
  /// reaches a metre further than from
  /// the ground.
  func testRangedFromAbove() {
    let shot = Fixtures.hit(
      "Shot", power: 10, reach: .ranged(300)
    )
    // From the platform's far edge to a
    // foe 4 m off on the ground: 300 of
    // reach, 40 for its edge, 100 more
    // for the height; a step off it, out
    // of reach.
    let far = Fixtures.field(
      [platform],
      party: Fixtures.unit(
        "A", abilities: [shot]
      ),
      at: Point(x: 800, y: 400),
      end: Point(x: 1200, y: 400)
    )
    XCTAssertTrue(
      far.inRange(
        shot,
        from: far.units[0].place,
        by: far.units[0],
        to: far.units[1]
      )
    )
    XCTAssertFalse(
      far.inRange(
        shot,
        from: Point(x: 801, y: 400),
        by: far.units[0],
        to: far.units[1]
      )
    )
  }

  /// Melee only, 128 cm across from a foe
  /// on the rampart's edge: a straight
  /// step of 1 cm looks enough on the
  /// level but isn't, a metre down; the
  /// AI walks round to where it reaches
  /// and strikes (the ramparts' stalls).
  func testStrikesUpOntoTheRampart() throws {
    let claw = Fixtures.hit(
      "Claw", power: 10, reach: .melee(50)
    )
    let fight = Battle(
      party: [
        Fixtures.unit(
          "A", abilities: [claw]
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: .ramparts,
      places: [
        Point(x: 699, y: 213),
        Point(x: 827, y: 206),
      ]
    )
    let turn = try XCTUnwrap(
      fight.choice(by: .basic)
    )
    XCTAssertNotNil(turn.action)
    XCTAssertNotNil(turn.before)
  }

  /// The ramparts: two, mirrored, a
  /// metre up.
  func testRamparts() {
    let arena = Arena.ramparts
    XCTAssertEqual(arena.grounds.count, 2)
    XCTAssertEqual(
      arena.rise(at: Point(x: 750, y: 135)),
      100
    )
    XCTAssertEqual(
      arena.rise(at: Point(x: 750, y: 665)),
      100
    )
    XCTAssertEqual(
      arena.rise(at: Point(x: 750, y: 400)),
      0
    )
  }
}
