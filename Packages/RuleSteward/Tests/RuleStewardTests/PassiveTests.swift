@testable import RuleSteward
import XCTest

/// A turn's start as a step of its own:
/// layers that recharge or regrow are
/// logged, so a screen can show them.
final class PassiveTests: XCTestCase {
  func testTurnStartIsLogged() throws {
    let worn = Fixtures.unit(
      "A",
      layers: [
        Layer(
          "Shield",
          material: .energy,
          points: 100,
          recharge: 40
        ),
        Layer(
          "Hide",
          material: .flesh,
          points: 100,
          regrows: 15
        ),
      ]
    )
    var battle = Battle(
      party: [worn],
      foes: [Fixtures.unit("B", speed: 50)],
      places: Fixtures.together(2)
    )
    battle.units[0].layers = [20, 50]
    try battle.beginTurn()
    try battle.beginTurn()
    XCTAssertEqual(
      Fixtures.lines(battle),
      [
        "[100] A",
        "  A's Shield recharges +40 (60)",
        "  A's Hide regrows +15 (65)",
      ]
    )
    try battle.use(0, on: 1)
    XCTAssertEqual(battle.log.count, 5)
  }

  /// A nano swarm repairs the most worn
  /// layer by share left (the core, at a
  /// third, before the shell at half),
  /// never a broken one, and logs it; with
  /// nothing worn, nothing.
  func testRepairs() throws {
    let android = Unit(
      "A",
      kind: "test",
      stats: Stats(speed: 100),
      layers: [
        Layer(
          "Shell",
          material: .metal,
          points: 100
        ),
        Layer(
          "Core",
          material: .metal,
          points: 60
        ),
      ],
      expertise: [:],
      abilities: [Fixtures.poke],
      passives: [.repairs(15), .bodyguard]
    )
    XCTAssertEqual(android.repairs, 15)
    XCTAssertEqual(android.steadyAim, 0)
    var battle = Battle(
      party: [android],
      foes: [Fixtures.unit("B", speed: 50)],
      places: Fixtures.together(2)
    )
    battle.units[0].layers = [50, 20]
    try battle.beginTurn()
    let layers = battle.units[0].layers
    XCTAssertEqual(layers, [50, 35])
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  A's Core repaired +15 (35)"
    )
    var broken = battle
    broken.units[0].layers = [0, 60]
    broken.units[0].startTurn()
    let kept = broken.units[0].layers
    XCTAssertEqual(kept, [0, 60])
  }

  /// A steady aim adds to a ranged hit if
  /// the unit hasn't moved this turn: not
  /// after a move, nor to a melee hit.
  func testSteadyAim() throws {
    let jab = Fixtures.hit(
      "Jab", power: 100, reach: .melee(1000)
    )
    let archer = Fixtures.unit(
      "A",
      abilities: [Fixtures.poke, jab],
      passives: [.steadyAim(50)]
    )
    XCTAssertEqual(archer.steadyAim, 50)
    var battle = Battle(
      party: [archer],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [
        Point(x: 400, y: 400),
        Point(x: 1000, y: 400),
      ]
    )
    try battle.beginTurn()
    let still = battle.damage(
      Fixtures.poke, from: 0
    )
    let melee = battle.damage(jab, from: 0)
    try battle.move(
      to: Point(x: 410, y: 400)
    )
    let moved = battle.damage(
      Fixtures.poke, from: 0
    )
    XCTAssertEqual(still, moved * 3 / 2)
    XCTAssertEqual(
      melee,
      Rules.damage(
        jab,
        by: archer,
        intensity: Rules.intensity(
          at: battle.tick
        )
      )
    )
  }
}
