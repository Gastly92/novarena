@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

/// What the screens say of areas (0.0.67),
/// knockbacks (0.0.68) and drains
/// (0.0.69).
@MainActor
final class AreaSaysTests: XCTestCase {
  private let skin = Layer(
    "Skin", material: .flesh, points: 1000
  )
  /// A cut that knocks back 1 m.
  private let ram = Ability(
    "Ram",
    power: 100,
    kind: .slash,
    discipline: .unarmed,
    push: 100
  )

  /// A test unit in skin.
  private func unit(
    _ name: String,
    layer: Layer,
    speed: Int = 100,
    abilities: [Ability] = []
  ) -> RuleSteward.Unit {
    RuleSteward.Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: [layer],
      abilities: abilities
    )
  }

  /// A skill that knocks back says how
  /// far in its Info.
  func testPushInfo() {
    XCTAssertEqual(ram.effectLines, [
      """
      Pushes its target back 1 m: further \
      if small, less if large
      """,
    ])
  }

  /// A skill that drains says what, at
  /// most, in its Info and its preview.
  func testDrain() throws {
    let sap = Ability(
      "Sap",
      power: 100,
      kind: .slash,
      discipline: .unarmed,
      drain: Drain(.stamina, 25)
    )
    XCTAssertEqual(sap.effectLines, [
      """
      Drains up to 25 stamina from its \
      target
      """,
    ])
    let battle = Battle(
      party: [
        unit(
          "A",
          layer: skin,
          speed: 200,
          abilities: [sap]
        ),
      ],
      foes: [unit("B", layer: skin)],
      places: [
        Point(x: 600, y: 400),
        Point(x: 700, y: 400),
      ]
    )
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .lines(for: 1, in: battle).last,
      "Drains up to 25 stamina"
    )
  }

  /// A preview of a skill with an area
  /// says who else it catches and what
  /// it does to each (0.0.67).
  func testSplashPreview() throws {
    let blast = Ability(
      "Blast",
      power: 100,
      kind: .crush,
      discipline: .unarmed,
      splash: Splash(
        radius: 100, percent: 50
      )
    )
    let battle = Battle(
      party: [
        unit(
          "A",
          layer: skin,
          speed: 200,
          abilities: [blast]
        ),
      ],
      foes: [
        unit("B", layer: skin),
        unit("C", layer: skin),
      ],
      places: Array(
        repeating: Point(x: 600, y: 400),
        count: 3
      )
    )
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .lines(for: 1, in: battle),
      [
        "Skin −10%, 90% left",
        "The blast catches C",
        "Skin −5%, 95% left",
      ]
    )
  }

  /// A skill that knocks back says so
  /// in its Info, and its preview says
  /// how far the target goes; the token
  /// slides there (0.0.68).
  func testPush() throws {
    let battle = Battle(
      party: [
        unit(
          "A",
          layer: skin,
          speed: 200,
          abilities: [ram]
        ),
      ],
      foes: [unit("B", layer: skin)],
      places: [
        Point(x: 600, y: 400),
        Point(x: 700, y: 400),
      ]
    )
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .lines(for: 1, in: battle).last,
      "Pushed back 1 m"
    )
    let fight = Fight(
      battle, settings: .manual
    )
    fight.choose(0)
    fight.target(1)
    fight.use()
    let end = Point(x: 800, y: 400)
    XCTAssertEqual(
      fight.battle.units[1].place, end
    )
    let slide = fight.motion.tracks[1]?.last
    XCTAssertEqual(slide?.goal, end)
    XCTAssertEqual(
      slide?.from, battle.units[1].place
    )
  }
}
