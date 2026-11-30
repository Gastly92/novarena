@testable import RuleSteward
import XCTest

/// Walls block sight: a skill reaches a
/// target only in range and in sight.
final class SightTests: XCTestCase {
  /// A thin wall, 2 m tall, just before
  /// B's spot (900, 400).
  private let wall = Wall(
    x: 700, y: 300, width: 20, height: 200
  )

  /// A (a shot of `range`, `move` cm of
  /// movement) at `spot`, against B at
  /// (900, 400) behind the wall.
  private func battle(
    at spot: Point,
    range: Int,
    move: Int
  ) -> Battle {
    let shot = Fixtures.hit(
      "Shot",
      power: 10,
      reach: .ranged(range)
    )
    return Battle(
      party: [
        Fixtures.unit(
          "A", move: move, abilities: [shot]
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: [wall]
      ),
      places: [spot, Point(x: 900, y: 400)]
    )
  }

  /// Through the wall, no; past it, yes.
  func testSees() {
    let battle = battle(
      at: Point(x: 500, y: 400),
      range: 500,
      move: 0
    )
    let foe = Point(x: 900, y: 400)
    XCTAssertFalse(battle.sees(
      from: Point(x: 500, y: 400), to: foe
    ))
    XCTAssertTrue(battle.sees(
      from: Point(x: 500, y: 150), to: foe
    ))
  }

  /// In range behind the wall, a shot
  /// can't be used: unseen, not out of
  /// reach.
  func testUnseen() {
    var battle = battle(
      at: Point(x: 500, y: 400),
      range: 500,
      move: 0
    )
    Fixtures.expect(.unseen) {
      _ = try battle.forecast(
        Turn(action: Action(0, on: 1))
      )
    }
    Fixtures.expect(.unseen) {
      try battle.use(0, on: 1)
    }
  }

  /// Already in range but behind the wall,
  /// the AI walks round it until it sees
  /// B, then shoots.
  func testWalksIntoSight() throws {
    var battle = battle(
      at: Point(x: 500, y: 400),
      range: 500,
      move: 400
    )
    let turn = try XCTUnwrap(
      battle.approach(0, on: 1)
    )
    let shot = Action(0, on: 1)
    XCTAssertEqual(turn.action, shot)
    XCTAssertNotNil(turn.before)
    try battle.act(turn)
  }

  /// Standing off straight back from B
  /// would put the wall between them, so
  /// A stands off round it, in sight.
  func testStandsOffInSight() throws {
    let battle = battle(
      at: Point(x: 200, y: 400),
      range: 300,
      move: 500
    )
    let spot = try XCTUnwrap(
      battle.standoff(on: 1)
    )
    XCTAssertTrue(battle.sees(
      from: spot, to: Point(x: 900, y: 400)
    ))
  }

  /// Walking straight in would end in range
  /// but behind the wall, so the AI walks
  /// round it instead, and shoots.
  func testWalksRoundTheWall() throws {
    var battle = battle(
      at: Point(x: 200, y: 400),
      range: 300,
      move: 500
    )
    let turn = try XCTUnwrap(
      battle.approach(0, on: 1)
    )
    let shot = Action(0, on: 1)
    XCTAssertEqual(turn.action, shot)
    let spot = try XCTUnwrap(turn.before)
    XCTAssertNotEqual(spot.y, 400)
    try battle.act(turn)
  }
}
