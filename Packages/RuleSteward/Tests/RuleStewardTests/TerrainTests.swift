@testable import RuleSteward
import XCTest

/// Ground for the terrain tests.
extension Fixtures {
  /// Mud 3 by 2 m at 600-900 across,
  /// 300-500 down: double to cross.
  static let mud = Ground(
    x: 600,
    y: 300,
    width: 300,
    height: 200,
    name: "Mud",
    footing: .rough(200)
  )

  /// Vents 1 m square at 400-500 across,
  /// 350-450 down: a burn of 40.
  static let vents = Ground(
    x: 400,
    y: 350,
    width: 100,
    height: 100,
    name: "Vents",
    footing: .burning(40)
  )

  /// `party` (by default A, 300 cm of
  /// movement) at `start`, `foe` (by
  /// default B, slow) at `end`, among
  /// `grounds` and `walls`.
  static func field(
    _ grounds: [Ground],
    walls: [Wall] = [],
    party: Unit = unit("A"),
    foe: Unit = unit("B", speed: 50),
    at start: Point = Point(x: 300, y: 400),
    end: Point = Point(x: 1300, y: 400)
  ) -> Battle {
    Battle(
      party: [party],
      foes: [foe],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: walls,
        grounds: grounds
      ),
      places: [start, end]
    )
  }
}

/// Rough ground costs more to cross:
/// walks, paths and the move area.
final class TerrainTests: XCTestCase {
  private let mud = Fixtures.mud
  private let vents = Fixtures.vents

  /// How much of a line lies on the mud:
  /// across, down, slanting, backward,
  /// past it, and stopping short.
  func testSpan() {
    let span = { (one: Point, two: Point) in
      self.mud.span(from: one, to: two)
    }
    let point = { Point(x: $0, y: $1) }
    XCTAssertEqual(
      span(
        point(300, 400), point(1200, 400)
      ),
      300
    )
    XCTAssertEqual(
      span(
        point(700, 100), point(700, 700)
      ),
      200
    )
    XCTAssertEqual(
      span(
        point(1200, 400), point(300, 400)
      ),
      300
    )
    XCTAssertEqual(
      span(
        point(500, 200), point(1000, 600)
      ),
      320
    )
    XCTAssertEqual(
      span(
        point(300, 100), point(1200, 100)
      ),
      0
    )
    XCTAssertEqual(
      span(
        point(300, 400), point(500, 400)
      ),
      0
    )
    XCTAssertTrue(
      mud.contains(point(600, 500))
    )
    XCTAssertFalse(
      mud.contains(point(599, 400))
    )
  }

  /// Walking costs its length, and as much
  /// again across the mud; burning ground
  /// costs the usual.
  func testWalk() {
    let arena = Arena(
      width: 1500,
      height: 800,
      grounds: [mud, vents]
    )
    XCTAssertEqual(
      arena.walk(
        from: Point(x: 300, y: 400),
        to: Point(x: 1200, y: 400)
      ),
      1200
    )
    XCTAssertEqual(
      arena.pace(at: Point(x: 450, y: 400)),
      100
    )
    XCTAssertEqual(
      arena.pace(at: Point(x: 700, y: 400)),
      200
    )
    XCTAssertTrue(
      arena.burns(Point(x: 450, y: 400))
    )
    XCTAssertFalse(
      arena.burns(Point(x: 700, y: 400))
    )
  }

  /// Round the mud, not through it, when
  /// that's cheaper; through it when
  /// round is longer.
  func testPathAround() throws {
    let end = Point(x: 1200, y: 400)
    let around = Fixtures.field([mud])
    let legs = try XCTUnwrap(
      around.path(
        for: around.units[0], to: end
      )
    )
    XCTAssertGreaterThan(legs.count, 1)
    XCTAssertFalse(legs.contains {
      around.arena.pace(at: $0) > 100
    })
    let cost = around.length(
      of: legs, for: around.units[0]
    )
    XCTAssertLessThan(cost, 1200)
    // A strip 20 cm wide the whole height:
    // straight over it.
    let strip = Ground(
      x: 700,
      y: 0,
      width: 20,
      height: 800,
      name: "Ditch",
      footing: .rough(200)
    )
    let across = Fixtures.field([strip])
    XCTAssertEqual(
      across.path(
        for: across.units[0], to: end
      ),
      [end]
    )
    XCTAssertEqual(
      across.length(
        of: [end], for: across.units[0]
      ),
      920
    )
  }

  /// Through a gap the hidden grid can't
  /// fit, straight, mud and all.
  func testNarrowGap() {
    let sides = [
      Wall(
        x: 600,
        y: 100,
        width: 105,
        height: 600
      ),
      Wall(
        x: 787,
        y: 100,
        width: 113,
        height: 600
      ),
    ]
    let bog = Ground(
      x: 600,
      y: 300,
      width: 300,
      height: 200,
      name: "Bog",
      footing: .rough(200)
    )
    let gap = Fixtures.field(
      [bog],
      walls: sides,
      at: Point(x: 746, y: 200)
    )
    let end = Point(x: 746, y: 600)
    XCTAssertEqual(
      gap.path(for: gap.units[0], to: end),
      [end]
    )
  }

  /// Along a walk into the mud, movement
  /// goes half as far there.
  func testAlong() {
    let walk = Fixtures.field([mud])
    XCTAssertEqual(
      walk.along(
        [Point(x: 1200, y: 400)],
        for: walk.units[0],
        by: 500
      ),
      Point(x: 700, y: 400)
    )
    XCTAssertEqual(
      walk.along(
        [Point(x: 500, y: 400)],
        for: walk.units[0],
        by: 100
      ),
      Point(x: 400, y: 400)
    )
  }

  /// The move area stops short in the mud.
  func testArea() {
    let area = Fixtures.field([mud])
      .moveArea
    let spot = { (x: Int, y: Int) in
      area.contains(Point(x: x, y: y))
    }
    XCTAssertTrue(spot(600, 400))
    XCTAssertFalse(spot(640, 400))
    XCTAssertFalse(spot(700, 400))
  }
}
