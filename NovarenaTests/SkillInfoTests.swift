@testable import Novarena
import RuleSteward
import XCTest

/// What the skill list says of each
/// skill: its costs, reach and weight, and
/// how its kind meets each layer.
@MainActor
final class SkillInfoTests: XCTestCase {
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
      "No effect on energy and stone",
    ])
  }

  /// What a blow off the front does
  /// (D4): a sweep, a backstab.
  func testKindLinesAngle() {
    let blade = Unit.gerald.abilities[0]
    XCTAssertEqual(
      blade.kindLines.last,
      """
      Up to 30% more the further round \
      from the front it lands
      """
    )
    let cut = Unit.wren.abilities[0]
    XCTAssertEqual(
      cut.kindLines.last,
      "50% more from behind"
    )
  }

  func testWeightLabels() {
    let labels = [
      Weight.light, .normal, .heavy,
    ].map(\.label)
    XCTAssertEqual(
      labels, ["Light", nil, "Heavy"]
    )
  }
}
