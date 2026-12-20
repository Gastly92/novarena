@testable import Novarena
import RuleSteward
import XCTest

/// What the battle screen says an ability
/// would do, before it's used.
@MainActor
final class PreviewTests: XCTestCase {
  /// A unit made for one case: trained
  /// unarmed, in `layers`.
  private static func unit(
    _ name: String,
    speed: Int = 100,
    layers: [Layer] = [],
    abilities: [Ability] = [],
    passives: [Passive] = []
  ) -> RuleSteward.Unit {
    RuleSteward.Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: layers,
      abilities: abilities,
      passives: passives
    )
  }

  /// A battle with everyone on one spot, so
  /// everyone is in reach.
  private func together(
    party: [RuleSteward.Unit],
    foes: [RuleSteward.Unit]
  ) -> Battle {
    Battle(
      party: party,
      foes: foes,
      places: Array(
        repeating: Point(x: 600, y: 400),
        count: party.count + foes.count
      )
    )
  }

  /// The lines for the first ability on
  /// `target`.
  private func lines(
    _ battle: Battle,
    on target: Int
  ) throws -> [String] {
    try battle.forecast(0, on: target)
      .lines(for: target, in: battle)
  }

  /// Gerald's Holy Blade, 1000 at 92%,
  /// 920: off Ashka's hide (4900 to 3980,
  /// 81%), or off Kestrel-9's energy
  /// shield (1500 to 580, 38%). Foes'
  /// layers show in percent.
  func testLayers() throws {
    let battle = together(
      party: [.gerald, .oswin],
      foes: [.ashka, .kestrel]
    )
    XCTAssertEqual(
      try lines(battle, on: 2),
      ["Ember Hide −19%, 81% left"]
    )
    XCTAssertEqual(
      try lines(battle, on: 3),
      ["Energy Shield −62%, 38% left"]
    )
  }

  /// Oswin's Tower Shield, 2800 to 1880.
  func testBodyguardTakesIt() throws {
    let battle = together(
      party: [.gerald],
      foes: [.ashka, .oswin]
    )
    XCTAssertEqual(
      try lines(battle, on: 1),
      [
        "Oswin takes it instead",
        "Tower Shield −33%, 67% left",
      ]
    )
  }

  /// The party's own layers stay exact;
  /// foes' are in percent, rounded down,
  /// but never 0% while some is left.
  func testExactForTheParty() {
    let battle = Battle(
      party: [.gerald],
      foes: [.ashka]
    )
    let gerald = battle.units[0]
    XCTAssertEqual(
      gerald.says(0, left: 1500),
      "Plate 1,500 of 2,700"
    )
    XCTAssertEqual(
      gerald.says(
        0, losing: 400, left: 1500
      ),
      "Plate −400, 1,500 left"
    )
    XCTAssertEqual(
      gerald.says(
        1, gaining: 200, now: 500
      ),
      "Body +200: 300 → 500 of 2,310"
    )
    let ashka = battle.units[1]
    XCTAssertEqual(
      ashka.says(0, left: 1),
      "Ember Hide 1%"
    )
    XCTAssertEqual(
      ashka.says(0, left: 0),
      "Ember Hide 0%"
    )
  }

  func testImmune() throws {
    let flame = Ability(
      "Flame",
      power: 50,
      kind: .burn,
      discipline: .unarmed
    )
    let battle = together(
      party: [
        Self.unit(
          "Caster", abilities: [flame]
        ),
      ],
      foes: [.ashka]
    )
    XCTAssertEqual(
      try lines(battle, on: 1), ["Immune"]
    )
  }

  /// A skill with an area on an immune
  /// target still catches those near:
  /// the preview says both, and an
  /// immune unit caught too (Dot's
  /// review).
  func testImmuneCentre() throws {
    let flame = Ability(
      "Flame",
      power: 100,
      kind: .burn,
      discipline: .unarmed,
      splash: Splash(
        radius: 100, percent: 50
      )
    )
    let skin = Layer(
      "Skin", material: .metal, points: 1000
    )
    let battle = together(
      party: [
        Self.unit(
          "Caster",
          speed: 200,
          abilities: [flame]
        ),
      ],
      foes: [
        .ashka,
        Self.unit("Rat", layers: [skin]),
      ]
    )
    XCTAssertEqual(
      try lines(battle, on: 1),
      [
        "Immune",
        "The blast catches Rat",
        "Skin −5%, 95% left",
      ]
    )
    XCTAssertEqual(
      try lines(battle, on: 2),
      [
        "Skin −10%, 90% left",
        "The blast catches Ashka",
        "Immune",
      ]
    )
  }

  /// Breaking the last layer, the body,
  /// knocks out (D3).
  func testBreaksTheBody() throws {
    let battle = together(
      party: [.gerald],
      foes: [rat()]
    )
    XCTAssertEqual(
      try lines(battle, on: 1),
      [
        "Hide −100%, 0% left",
        "Knocked out",
        "Wins the battle",
      ]
    )
  }

  /// With a last stand, it only exposes.
  func testExposes() throws {
    let battle = together(
      party: [.gerald],
      foes: [rat([.lastStand])]
    )
    XCTAssertEqual(
      try lines(battle, on: 1),
      [
        "Hide −100%, 0% left",
        "Exposed: the next hit knocks out",
      ]
    )
  }

  /// A rat with 10 points of hide.
  private func rat(
    _ passives: [Passive] = []
  ) -> RuleSteward.Unit {
    let hide = Layer(
      "Hide", material: .flesh, points: 10
    )
    return Self.unit(
      "Rat",
      speed: 50,
      layers: [hide],
      passives: passives
    )
  }

  /// With nothing left, any hit knocks out.
  func testFinishingBlow() throws {
    let battle = together(
      party: [.gerald],
      foes: [Self.unit("Rat", speed: 50)]
    )
    XCTAssertEqual(
      try lines(battle, on: 1),
      ["Knocked out", "Wins the battle"]
    )
  }

  /// A turn with no action says nothing
  /// about a foe.
  func testNoAction() throws {
    let battle = Battle(
      party: [.gerald],
      foes: [.ashka]
    )
    let lines = try battle.forecast(Turn())
      .lines(for: 1, in: battle)
    XCTAssertTrue(lines.isEmpty)
  }

  /// The screen's previews: none until an
  /// ability is picked; the turn order
  /// after waiting even then. At the
  /// start, every foe is out of Gerald's
  /// reach.
  func testFightPreviews() {
    let start = Fight()
    let none = start.preview(of: 2)
    XCTAssertTrue(none.isEmpty)
    XCTAssertEqual(
      start.queueAfter.last?.unit.name,
      "Gerald"
    )
    let aiming = Fight(stage: .aiming)
    XCTAssertEqual(
      aiming.preview(of: 2),
      ["Out of reach"]
    )
    XCTAssertEqual(
      aiming.queueAfter.map(\.unit.name),
      [
        "Ashka", "Kestrel-9",
        "Oswin", "Gerald",
      ]
    )
  }
}
