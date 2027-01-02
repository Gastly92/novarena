@testable import RuleSteward
import XCTest

/// How the minds aim a cone or a line
/// (0.0.96), and what the screen draws
/// of one.
final class ShapeMindTests: XCTestCase {
  /// A cold breath 3 m out.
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

  /// A (quick, with `abilities`) at
  /// (600, 400); foe B at `spot`, behind
  /// a wall at x 1000 if `walled`.
  private func battle(
    _ abilities: [Ability],
    foe spot: Point,
    walled: Bool = false,
    hide: Int = 1000
  ) -> Battle {
    let wall = Wall(
      x: 1000, y: 300, width: 20, height: 200
    )
    return Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          abilities: abilities
        ),
      ],
      foes: [Fixtures.unit("B", hide: hide)],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: walled ? [wall] : []
      ),
      places: [Point(x: 600, y: 400), spot]
    )
  }

  /// Both minds aim it straight at the
  /// foe; out of reach, they walk just
  /// into reach first.
  func testAimsAtTheFoe() throws {
    let near = Point(x: 800, y: 400)
    var fight = battle(
      [Self.breath], foe: near
    )
    let straight = Turn(
      action: Action(0, on: 0, at: near)
    )
    XCTAssertEqual(
      fight.plainChoice, straight
    )
    XCTAssertEqual(
      fight.choice(by: .tactical)?.action,
      straight.action
    )
    try fight.act(straight)
    XCTAssertEqual(
      fight.units[1].layers, [885]
    )
    let far = Point(x: 1100, y: 400)
    let walk = try XCTUnwrap(battle(
      [Self.breath], foe: far
    ).plainChoice)
    XCTAssertEqual(
      walk.before, Point(x: 762, y: 400)
    )
    XCTAssertEqual(
      walk.action, Action(0, on: 0, at: far)
    )
  }

  /// What the screen draws: a cone as a
  /// fan from the unit, a line as a
  /// strip, shorter where a wall stops
  /// it.
  func testOutline() {
    let far = Point(x: 1100, y: 400)
    let skills = [
      Self.breath, Self.beam, Fixtures.poke,
    ]
    let fight = battle(skills, foe: far)
    let fan = fight.outline(
      of: Action(0, on: 0, at: far)
    )
    XCTAssertEqual(fan.count, 10)
    XCTAssertEqual(
      fan.first, Point(x: 600, y: 400)
    )
    XCTAssertEqual(
      fan[5], Point(x: 900, y: 400)
    )
    XCTAssertEqual(
      fight.outline(
        of: Action(1, on: 0, at: far)
      ),
      [
        Point(x: 600, y: 420),
        Point(x: 1200, y: 420),
        Point(x: 1200, y: 380),
        Point(x: 600, y: 380),
      ]
    )
    let walled = battle(
      skills, foe: far, walled: true
    )
    XCTAssertEqual(
      walled.outline(
        of: Action(1, on: 0, at: far),
        from: Point(x: 700, y: 400)
      ),
      [
        Point(x: 700, y: 420),
        Point(x: 999, y: 420),
        Point(x: 999, y: 380),
        Point(x: 700, y: 380),
      ]
    )
  }

  /// Nothing to draw for a poke, with
  /// no spot or way to go by, a skill
  /// it hasn't, or once it's over.
  func testNoOutline() throws {
    let far = Point(x: 1100, y: 400)
    let skills = [
      Self.breath, Self.beam, Fixtures.poke,
    ]
    let fight = battle(skills, foe: far)
    let none = [
      Action(2, on: 0, at: far),
      Action(0, on: 0),
      Action(
        0, on: 0, at: Point(x: 600, y: 400)
      ),
      Action(9, on: 0, at: far),
    ]
    for action in none {
      XCTAssertEqual(
        fight.outline(of: action), []
      )
    }
    var over = battle(
      skills, foe: far, hide: 5
    )
    try over.act(
      Turn(action: Action(2, on: 1))
    )
    XCTAssertNotNil(over.winner)
    XCTAssertEqual(
      over.outline(
        of: Action(0, on: 0, at: far)
      ),
      []
    )
  }
}
