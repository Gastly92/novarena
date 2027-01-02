@testable import Novarena
import RuleSteward
import XCTest

/// Taking statuses off (0.0.92): what
/// the screens say of a skill that does,
/// and of one that preys on a status.
@MainActor
final class StripSaysTests: XCTestCase {
  /// A skill that strips `strip`, a
  /// heal or a hit.
  private func skill(
    _ kind: RuleSteward.Kind,
    _ strip: Strip
  ) -> Ability {
    Ability(
      "Skill",
      power: 10,
      kind: kind,
      discipline: .faith,
      strips: strip
    )
  }

  /// One against one, in reach of each
  /// other.
  private func duel(
    _ party: RuleSteward.Unit,
    _ foe: RuleSteward.Unit
  ) -> Battle {
    Battle(
      party: [party],
      foes: [foe],
      places: [
        Point(x: 450, y: 400),
        Point(x: 700, y: 400),
      ]
    )
  }

  /// The Info of the three skills that
  /// have them: Grace, Ice Shard and
  /// Judgement Thrust.
  func testInfo() {
    XCTAssertEqual(
      Unit.maren.abilities[2].stripLine,
      """
      Takes the newest hex or condition \
      off its target
      """
    )
    XCTAssertEqual(
      Unit.isolde.abilities[2].stripLine,
      """
      Takes the newest enchantment or \
      stance off a foe it wears down
      """
    )
    XCTAssertEqual(
      Unit.gerald.abilities[1].preyLine,
      "25% more against a hexed foe"
    )
    let blade = Unit.gerald.abilities[0]
    XCTAssertNil(blade.stripLine)
    XCTAssertNil(blade.preyLine)
    XCTAssertEqual(
      Unit.isolde.abilities[2].effects.last,
      """
      Takes the newest enchantment or \
      stance off a foe it wears down
      """
    )
  }

  /// A strip of every status, and each
  /// kind a skill can prey on.
  func testEveryKind() {
    XCTAssertEqual(
      skill(.mend, .all).stripLine,
      """
      Takes every hex and condition off \
      its target
      """
    )
    XCTAssertEqual(
      skill(.slash, .all).stripLine,
      """
      Takes every enchantment and stance \
      off a foe it wears down
      """
    )
    let kinds: [Status.Kind] = [
      .condition, .enchantment,
      .stance, .hex,
    ]
    XCTAssertEqual(
      kinds.map(\.bearer),
      [
        "a foe with a condition",
        "an enchanted foe",
        "a foe in a stance",
        "a hexed foe",
      ]
    )
  }

  /// Axiom wraps itself in its Nano
  /// Shroud; Isolde's Ice Shard then
  /// previews taking it off.
  func testDispel() throws {
    var battle = duel(.isolde, .axiom)
    try battle.act(Turn())
    try battle.act(Turn(
      bonuses: [Action(3, on: 1)]
    ))
    let fight = Fight(
      battle, settings: .manual
    )
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertEqual(
      fight.preview(of: 1, with: 2).last,
      "Takes off Shrouded"
    )
  }

  /// Rosie's Falling Star sets Maren
  /// alight; her Grace then previews
  /// taking Burning off herself.
  func testCleanse() throws {
    var battle = duel(.maren, .rosie)
    try battle.act(Turn())
    let spot = battle.units[0].place
    try battle.act(Turn(
      action: Action(1, on: 1, at: spot)
    ))
    let fight = Fight(
      battle, settings: .manual
    )
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertEqual(
      fight.preview(of: 0, with: 2).last,
      "Takes off Burning"
    )
  }
}
