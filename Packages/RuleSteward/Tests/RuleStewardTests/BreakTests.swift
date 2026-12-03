@testable import RuleSteward
import XCTest

/// Breaking walls: skills aimed at them
/// wear them down by their material, and
/// a broken wall stands in nobody's way.
final class BreakTests: XCTestCase {
  /// A stone wall of `points` at 500-600
  /// across, 300-500 down (and `more`); A
  /// at (400, 400) with `abilities`, B far
  /// off.
  private func battle(
    points: Int = 30,
    abilities: [Ability] = [Fixtures.poke],
    more: [Wall] = []
  ) -> Battle {
    let wall = Wall(
      x: 500,
      y: 300,
      width: 100,
      height: 200,
      points: points
    )
    let unit = Fixtures.unit(
      "A", abilities: abilities
    )
    return Battle(
      party: [unit],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: [wall] + more
      ),
      places: [
        Point(x: 400, y: 400),
        Point(x: 1300, y: 400),
      ]
    )
  }

  /// The first ability on the wall, as
  /// forecast.
  private func strike(
    _ battle: Battle
  ) throws -> Strike {
    let wall = battle.target(wall: 0)
    let forecast = try battle.forecast(
      0, on: wall
    )
    return try XCTUnwrap(forecast.strike)
  }

  /// A wall's target id comes after the
  /// units'; ids past the walls, or a
  /// unit's, aim at no wall.
  func testTargets() {
    let battle = battle()
    XCTAssertEqual(battle.target(wall: 0), 2)
    XCTAssertEqual(battle.wall(of: 2), 0)
    XCTAssertNil(battle.wall(of: 1))
    XCTAssertNil(battle.wall(of: 3))
    let name = battle.name(of: 2)
    XCTAssertEqual(name, "Wall")
    XCTAssertNil(battle.approach(0, on: 2))
    let wall = battle.arena.walls[0]
    XCTAssertTrue(
      wall.contains(Point(x: 550, y: 400))
    )
    XCTAssertFalse(
      wall.contains(Point(x: 450, y: 400))
    )
  }

  /// Pokes (crush, strong on stone) wear
  /// the wall down, as forecast, until it
  /// breaks; broken, it no longer blocks
  /// standing or sight.
  func testBreaks() throws {
    var battle = battle()
    let first = try strike(battle)
    XCTAssertEqual(first.hit, 2)
    XCTAssertFalse(first.knocksOut)
    XCTAssertFalse(first.immune)
    let lost = try XCTUnwrap(
      first.losses.first
    ).lost
    let turn = Turn(
      action: Action(0, on: 2)
    )
    try battle.act(turn)
    let left = battle.arena.walls[0].left
    XCTAssertEqual(left, 30 - lost)
    while battle.arena.walls[0].isStanding {
      battle.playPlainly(turns: 1)
      try? battle.act(turn)
    }
    let lines = Fixtures.lines(battle)
    XCTAssertTrue(
      lines.contains("  Wall breaks")
    )
    let arena = battle.arena
    XCTAssertTrue(arena.standing.isEmpty)
    XCTAssertTrue(arena.holds(
      Point(x: 550, y: 400), size: .medium
    ))
    XCTAssertTrue(battle.sees(
      from: Point(x: 400, y: 400),
      to: Point(x: 700, y: 400)
    ))
  }

  /// A forecast shows the break; slash
  /// barely marks stone.
  func testForecastsTheBreak() throws {
    let breaks = try strike(
      battle(points: 5)
    )
    XCTAssertTrue(breaks.knocksOut)
    let fire = Fixtures.hit(
      "Fire", power: 10, kind: .burn
    )
    let burned = try strike(
      battle(abilities: [fire])
    )
    let crushed = try strike(battle())
    XCTAssertLessThan(
      burned.losses.first?.lost ?? 0,
      crushed.losses.first?.lost ?? 0
    )
  }

  /// Blades and points can't be aimed at
  /// stone (a sword doesn't chip a
  /// pillar); on other walls they meet the
  /// material as on a layer of it.
  func testBladesDontChipStone() {
    let cut = Fixtures.hit(
      "Cut", power: 10, kind: .slash
    )
    let stab = Fixtures.hit(
      "Stab", power: 10, kind: .pierce
    )
    let bad = Mistake.badTarget
    XCTAssertEqual(mistake([cut]), bad)
    XCTAssertEqual(mistake([stab]), bad)
    XCTAssertEqual(
      Rules.matchup(wall: .slash, .wood),
      Rules.matchup(.slash, .wood)
    )
    XCTAssertEqual(
      Rules.matchup(wall: .crush, .stone),
      Rules.matchup(.crush, .stone)
    )
  }

  /// Why `abilities` can't be used on the
  /// wall, with `more` walls.
  private func mistake(
    _ abilities: [Ability],
    more: [Wall] = []
  ) -> Mistake? {
    let battle = battle(
      abilities: abilities, more: more
    )
    do {
      _ = try strike(battle)
      return nil
    } catch {
      return error as? Mistake
    }
  }

  /// Not with a heal, nor out of reach,
  /// nor past another wall, nor without
  /// the pools to pay.
  func testCant() {
    let heal = Ability(
      "Mend",
      power: 10,
      kind: .mend,
      discipline: .unarmed,
      reach: Fixtures.far
    )
    let jab = Fixtures.hit(
      "Jab", power: 10, reach: .melee(10)
    )
    let dear = Ability(
      "Dear",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      costs: [.stamina: 50],
      reach: Fixtures.far
    )
    let screen = Wall(
      x: 440, y: 380, width: 10, height: 40
    )
    let cases: [(Mistake, Mistake?)] = [
      (.badTarget, mistake([heal])),
      (.outOfReach, mistake([jab])),
      (
        .unseen,
        mistake(
          [Fixtures.poke], more: [screen]
        )
      ),
      (.cantAfford, mistake([dear])),
    ]
    for (want, got) in cases {
      XCTAssertEqual(got, want)
    }
  }
}
