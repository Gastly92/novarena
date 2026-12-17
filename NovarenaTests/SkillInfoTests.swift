@testable import Novarena
import RuleSteward
import XCTest

/// What the skill list says of each
/// skill: its costs, reach and weight;
/// and its Info: how its kind meets each
/// layer, what facing does and what else
/// it does.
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
  /// each: slash, with nothing else, the
  /// same from every side, free, a main
  /// action.
  func testKindLines() {
    let cut = Ability(
      "Cut",
      power: 10,
      kind: .slash,
      discipline: .blades
    )
    XCTAssertEqual(cut.matchupLines, [
      "Strong on flesh",
      "Weak on leather, metal, and stone",
    ])
    XCTAssertEqual(cut.effectLines, ["None"])
    XCTAssertEqual(
      cut.facingLine,
      "The same from every side"
    )
    XCTAssertEqual(cut.costSays, "Free")
    XCTAssertEqual(
      cut.actionSays(among: [cut]),
      "Main action"
    )
  }

  /// Costs as a list, and a bonus
  /// action's uses a turn.
  func testInfoFacts() {
    let jab = Ability(
      "Jab",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      costs: [
        .stamina: 30, .movement: 200,
      ],
      bonus: Bonus("Quick", perTurn: 2)
    )
    XCTAssertEqual(
      jab.costSays,
      "200 movement and 30 stamina"
    )
    XCTAssertEqual(
      jab.actionSays(among: [jab]),
      "Bonus action, 2 a turn"
    )
  }

  /// Isolde's two cantrips share one
  /// bonus a turn, so each names the
  /// other (Dot, on 0.0.54).
  func testSharedBonus() throws {
    let all = Unit.isolde.abilities
    let shard = try XCTUnwrap(
      all.first { $0.name == "Ice Shard" }
    )
    let touch = try XCTUnwrap(
      all.first { $0.name == "Chill Touch" }
    )
    XCTAssertEqual(
      shard.actionSays(among: all),
      """
      Bonus action, 1 a turn, shared with \
      Chill Touch
      """
    )
    XCTAssertEqual(
      touch.actionSays(among: all),
      """
      Bonus action, 1 a turn, shared with \
      Ice Shard
      """
    )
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
    XCTAssertEqual(stab.matchupLines, [
      "Weak on metal and stone",
    ])
    XCTAssertEqual(stab.effectLines, [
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
    XCTAssertEqual(spear.matchupLines, [
      "Strong on ember",
    ])
    XCTAssertEqual(spear.effectLines, [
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
    XCTAssertEqual(mend.effectLines, [
      "None",
    ])
    XCTAssertEqual(mend.matchupLines, [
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
      blade.facingLine,
      """
      Up to 30% more the further round \
      from the front it lands
      """
    )
    let cut = Unit.wren.abilities[0]
    XCTAssertEqual(
      cut.facingLine,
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
    let says = [
      Weight.light, .normal, .heavy,
    ].map(\.says)
    XCTAssertEqual(says, [
      "Light: the next turn comes sooner",
      "Normal",
      "Heavy: the next turn comes later",
    ])
  }
}
