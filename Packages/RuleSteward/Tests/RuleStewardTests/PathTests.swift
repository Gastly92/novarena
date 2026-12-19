@testable import RuleSteward
import XCTest

/// Walking round what's in the way.
final class PathTests: XCTestCase {
  /// A wall 1 by 2 m between A (with 600
  /// cm of movement) and the spot beyond
  /// it; B far off.
  private func walled() -> Battle {
    Battle(
      party: [Fixtures.unit("A", move: 600)],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: [
          Wall(
            x: 550,
            y: 300,
            width: 100,
            height: 200
          ),
        ]
      ),
      places: [
        place(400, 400),
        place(1300, 400),
      ]
    )
  }

  /// A walks straight through ally C to
  /// the spot beyond, but can't stop on
  /// C, and the area to stop in leaves it
  /// out; foe B in the same place is
  /// walked round.
  func testThroughAllies() {
    let lined = { (ally: Bool) in
      let other = Fixtures.unit("C")
      let far = Fixtures.unit(
        "B", speed: 50
      )
      return Battle(
        party: ally
          ? [Fixtures.unit("A"), other]
          : [Fixtures.unit("A")],
        foes: ally ? [far] : [other, far],
        places: [
          place(400, 400),
          place(500, 400),
          place(1300, 400),
        ]
      )
    }
    let spot = place(600, 400)
    let allies = lined(true)
    XCTAssertEqual(
      allies.path(to: spot), [spot]
    )
    let area = allies.moveArea
    XCTAssertTrue(area.contains(spot))
    XCTAssertFalse(
      area.contains(place(500, 400))
    )
    XCTAssertNotEqual(
      lined(false).path(to: spot), [spot]
    )
  }

  /// Nothing in the way: straight there.
  func testStraight() {
    let battle = walled()
    let spot = place(400, 600)
    let path = battle.path(to: spot)
    XCTAssertEqual(path, [spot])
    let cost = battle.cost(to: spot)
    XCTAssertEqual(cost, 200)
  }

  /// Past the wall: round its corners, each
  /// leg clear, about 500 cm (350
  /// straight); the
  /// walk goes there, and spots along it
  /// are on the way.
  func testRound() throws {
    var battle = walled()
    let mover = battle.units[0]
    let spot = place(750, 400)
    let legs = try XCTUnwrap(
      battle.path(to: spot)
    )
    XCTAssertGreaterThan(legs.count, 1)
    XCTAssertEqual(legs.last, spot)
    var from = mover.place
    for end in legs {
      XCTAssertTrue(battle.isClear(
        from: from, to: end, for: mover
      ))
      from = end
    }
    let cost = battle.cost(to: spot)
    XCTAssertGreaterThan(cost, 450)
    XCTAssertLessThanOrEqual(cost, 520)
    XCTAssertEqual(
      battle.along(
        legs, for: mover, by: cost + 50
      ),
      spot
    )
    XCTAssertEqual(
      battle.along(legs, for: mover, by: 0),
      mover.place
    )
    try battle.move(to: spot)
    let moved = battle.units[0].place
    XCTAssertEqual(moved, spot)
    // Facing on along its last leg, round
    // the wall, not straight through it
    // (Dot's review).
    let leg = legs[legs.count - 2]
    XCTAssertEqual(
      battle.units[0].facing,
      Rules.ray(Point(
        x: spot.x - leg.x,
        y: spot.y - leg.y
      ))
    )
  }

  /// Walled in on every side, a spot has no
  /// way there: it costs more than any
  /// unit has, a plan toward it goes
  /// straight, and the AI's melee unit
  /// can't get to B inside, so stays put.
  func testNoWay() throws {
    let box = [
      (800, 300, 200, 20),
      (800, 480, 200, 20),
      (800, 300, 20, 200),
      (980, 300, 20, 200),
    ].map {
      Wall(
        x: $0.0,
        y: $0.1,
        width: $0.2,
        height: $0.3
      )
    }
    let stab = Fixtures.hit(
      "Stab", power: 10, reach: .melee(10)
    )
    var battle = Battle(
      party: [
        Fixtures.unit(
          "A", move: 400, abilities: [stab]
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: Arena(
        width: 1500, height: 800, walls: box
      ),
      places: [
        place(400, 400),
        place(860, 360),
      ]
    )
    let inside = place(940, 440)
    XCTAssertNil(battle.path(to: inside))
    let cost = battle.cost(to: inside)
    XCTAssertEqual(cost, .max)
    XCTAssertEqual(
      battle.toward(
        inside, for: battle.units[0], by: 100
      ),
      place(499, 407)
    )
    Fixtures.expect(.tooFar) {
      try battle.move(to: inside)
    }
    let stuck = try XCTUnwrap(
      battle.approach(0, on: 1)
    )
    XCTAssertNil(stuck.before)
    XCTAssertNil(stuck.action)
  }

  /// With nobody on turn, no path.
  func testNoneOnceOver() {
    var over = Battle(
      party: [Fixtures.unit("A")],
      foes: [Fixtures.unit("B", hide: 0)],
      places: [
        place(400, 400),
        place(1100, 400),
      ]
    )
    over.playPlainly()
    XCTAssertNil(over.path(to: place(0, 0)))
  }

  /// A plan into the wall is pushed out
  /// its nearest side.
  func testOutOfTheWall() {
    let battle = walled()
    XCTAssertEqual(
      battle.reachable(
        toward: place(570, 400)
      ),
      place(510, 400)
    )
  }
}

/// Walking up to a target round what's
/// in the way.
extension PathTests {
  /// An ally in the way of a melee hit:
  /// the AI walks round it and hits; too
  /// far to get round this turn, it walks
  /// as far as it can; with no way, it
  /// stays put.
  func testDetours() throws {
    let stab = Fixtures.hit(
      "Stab", power: 10, reach: .melee(10)
    )
    let attacker = Fixtures.unit(
      "A", abilities: [stab]
    )
    let battle = Battle(
      party: [attacker, Fixtures.unit("C")],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [
        place(400, 400),
        place(500, 400),
        place(600, 400),
      ]
    )
    let turn = try XCTUnwrap(
      battle.approach(0, on: 2)
    )
    let action = turn.action
    XCTAssertEqual(action, Action(0, on: 2))
    let spot = try XCTUnwrap(turn.before)
    XCTAssertNotEqual(spot.y, 400)
    var after = battle
    try after.act(turn)
    let slow = Fixtures.unit(
      "A", move: 60, abilities: [stab]
    )
    let far = Battle(
      party: [slow, Fixtures.unit("C")],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [
        place(400, 400),
        place(500, 400),
        place(700, 400),
      ]
    )
    let short = try XCTUnwrap(
      far.approach(0, on: 2)
    )
    XCTAssertNil(short.action)
    XCTAssertNotNil(short.before)
  }

  /// Ally C plugs the only gap in a
  /// wall, foe B far beyond: no way round
  /// C, so A walks through it, as far as
  /// its move goes, without striking
  /// (Dot's review: the way round, with
  /// nowhere to go, left A standing).
  func testThroughWhenNoWayRound() throws {
    let wall = { (y: Int, height: Int) in
      Wall(
        x: 550,
        y: y,
        width: 100,
        height: height
      )
    }
    let stab = Fixtures.hit(
      "Stab", power: 10, reach: .melee(10)
    )
    let battle = Battle(
      party: [
        Fixtures.unit(
          "A", abilities: [stab]
        ),
        Fixtures.unit("C"),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: [wall(0, 350), wall(450, 350)]
      ),
      places: [
        place(400, 250),
        place(600, 400),
        place(1400, 400),
      ]
    )
    let turn = try XCTUnwrap(
      battle.approach(0, on: 2)
    )
    XCTAssertNil(turn.action)
    let spot = try XCTUnwrap(turn.before)
    XCTAssertGreaterThan(spot.x, 400)
  }

  /// Round an ally just in front of B,
  /// the first spots in reach graze the
  /// ally (walks pass 2 cm close; a stop
  /// can't), so the AI walks on to one it
  /// fits at, and hits.
  func testDetourSkipsTightSpots() throws {
    let swing = Fixtures.hit(
      "Swing", power: 10, reach: .melee(10)
    )
    var battle = Battle(
      party: [
        Fixtures.unit(
          "A", abilities: [swing]
        ),
        Fixtures.unit("C"),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [
        place(400, 400),
        place(550, 460),
        place(640, 400),
      ]
    )
    let turn = try XCTUnwrap(
      battle.approach(0, on: 2)
    )
    XCTAssertEqual(
      turn.action, Action(0, on: 2)
    )
    try battle.act(turn)
  }
}

/// The spot `x`, `y`, on the ground.
private func place(
  _ x: Int,
  _ y: Int
) -> Point {
  Point(x: x, y: y)
}
