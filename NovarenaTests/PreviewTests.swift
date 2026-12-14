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
      expertise: [.unarmed: 3],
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

  /// Gerald's Holy Blade, 1000 × 120% =
  /// 1200, at 92% 1104: off Ashka's hide
  /// (4200 to 3096, 73%), or off
  /// Kestrel-9's energy shield (1500 to
  /// 396, 26%). Foes' layers show in
  /// percent.
  func testLayers() throws {
    let battle = together(
      party: [.gerald, .oswin],
      foes: [.ashka, .kestrel]
    )
    XCTAssertEqual(
      try lines(battle, on: 2),
      ["Ember Hide −27%, 73% left"]
    )
    XCTAssertEqual(
      try lines(battle, on: 3),
      ["Energy Shield −74%, 26% left"]
    )
  }

  /// Oswin's Tower Shield, 2250 to 1146.
  func testBodyguardTakesIt() throws {
    let battle = together(
      party: [.gerald],
      foes: [.ashka, .oswin]
    )
    XCTAssertEqual(
      try lines(battle, on: 1),
      [
        "Oswin takes it instead",
        "Tower Shield −50%, 50% left",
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
      "Plate 1,500 of 2,860"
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

  /// Costs, a line per pool, by name.
  func testCostLines() {
    let rush = Ability(
      "Rush",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      costs: [.stamina: 30, .movement: 200]
    )
    XCTAssertEqual(
      rush.costLines,
      [
        "Costs 200 movement",
        "Costs 30 stamina",
      ]
    )
  }

  /// Reach in steps, whatever the skill
  /// (from 0.0.48's feedback).
  func testReachLabels() {
    typealias Unit = RuleSteward.Unit
    let cut = Unit.gerald.abilities[0]
    XCTAssertEqual(
      cut.reachLabel, "Melee, 1 step"
    )
    let fireball = Unit.ashka.abilities[1]
    XCTAssertEqual(
      fireball.reachLabel, "Range 10 steps"
    )
    let beam = Unit.kestrel.abilities[1]
    XCTAssertEqual(
      beam.reachLabel, "Range 9 steps"
    )
  }

  /// How a kind meets each layer, a line
  /// each: slash, with nothing else.
  func testKindLines() {
    let cut = Ability(
      "Cut",
      power: 10,
      kind: .slash,
      discipline: .blades
    )
    XCTAssertEqual(cut.kindLines, [
      "Strong on flesh",
      "Weak on leather, metal, and stone",
    ])
  }

  /// A pierce that lands under the
  /// outermost layer, passing through
  /// cloth.
  func testKindLinesUnder() {
    let stab = Ability(
      "Stab",
      power: 10,
      kind: .pierce,
      discipline: .blades,
      ignores: [.cloth],
      depth: 1
    )
    XCTAssertEqual(stab.kindLines, [
      "Weak on metal and stone",
      "Carries on through metal",
      "Lands under the outermost layer",
      "Passes through cloth",
    ])
  }

  /// Piercing, two layers under; and a
  /// heal: what it mends less and can't.
  func testKindLinesOther() {
    let spear = Ability(
      "Spear",
      power: 10,
      kind: .radiant,
      discipline: .blades,
      pierces: true,
      depth: 2
    )
    XCTAssertEqual(spear.kindLines, [
      "Strong on ember",
      """
      Carries on through every layer it \
      breaks
      """,
      "Lands 2 layers under the outermost",
    ])
    let mend = Ability(
      "Mend",
      power: 10,
      kind: .mend,
      discipline: .blades
    )
    XCTAssertEqual(mend.kindLines, [
      """
      Mends less: cloth, ember, leather, \
      metal, and wood
      """,
      "Can't mend: energy and stone",
    ])
  }

  func testWeightLabels() {
    let labels = [
      Weight.light, .normal, .heavy,
    ].map(\.label)
    XCTAssertEqual(
      labels, ["Light", nil, "Heavy"]
    )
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
