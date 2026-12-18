@testable import Novarena
import RuleSteward
import XCTest

/// The skills at one height (0.0.54):
/// when the card holds it, what each row
/// says, why Use is off, and Info, which
/// changes nothing.
@MainActor
final class FightSkillsTests: XCTestCase {
  /// The skills and the commander's turn
  /// hold the card's height (0.0.54's
  /// notes); not the commands or the
  /// outcome.
  func testHoldsCard() {
    let fight = Fight()
    XCTAssertFalse(fight.holdsCard)
    fight.showsSkills = true
    XCTAssertTrue(fight.holdsCard)
    fight.moving = true
    XCTAssertFalse(fight.holdsCard)
    let orders = Fight(stage: .commanding)
    XCTAssertTrue(orders.holdsCard)
    let over = Fight(stage: .end)
    over.showsSkills = true
    XCTAssertFalse(over.holdsCard)
  }

  /// What to pick before Use goes on: a
  /// skill, then a target; nothing once
  /// planned.
  func testUseHint() {
    let fight = Fight()
    fight.showsSkills = true
    XCTAssertEqual(
      fight.useHint,
      "Pick a skill, then a target"
    )
    fight.choose(0)
    XCTAssertNil(fight.aimed)
    XCTAssertEqual(
      fight.useHint,
      """
      Pick a target: tap it, or step \
      with the arrows
      """
    )
    XCTAssertNil(
      Fight(stage: .planned).useHint
    )
  }

  /// With Holy Blade planned on Ashka in
  /// reach, its row says what the plan
  /// does, the others nothing; out of
  /// reach, nothing (the foot says how
  /// far short). With no plan, each says
  /// what it would do to its target.
  func testRowPreview() {
    let fight = Fight(stage: .planned)
    let plan = fight.preview(of: 2)
    XCTAssertFalse(plan.isEmpty)
    XCTAssertEqual(fight.rowPreview(0), plan)
    XCTAssertTrue(
      fight.rowPreview(1).isEmpty
    )
    let short = Fight(stage: .reaching)
    XCTAssertFalse(short.canUse)
    XCTAssertNotNil(short.reachSays)
    XCTAssertTrue(
      short.rowPreview(0).isEmpty
    )
    let open = Fight(stage: .picking)
    XCTAssertEqual(
      open.rowPreview(0),
      open.skillPreview(0)
    )
  }

  /// Brimstone Comet planned on Oswin, in
  /// range behind a pillar: Use is off,
  /// and the foot says why, with Info
  /// open too, while the row says nothing
  /// (Dot, on 0.0.54).
  func testBlockedPlanSaysWhy() {
    let battle = Battle(
      party: [.ashka],
      foes: [.oswin],
      arena: .pillars,
      places: [
        Point(x: 450, y: 200),
        Point(x: 750, y: 200),
      ]
    )
    let fight = Fight(
      battle, settings: .manual
    )
    fight.showsSkills = true
    fight.choose(1)
    fight.target(1)
    XCTAssertNotNil(fight.aimed)
    XCTAssertFalse(fight.canUse)
    XCTAssertEqual(
      fight.reachSays, "Out of sight"
    )
    XCTAssertTrue(
      fight.rowPreview(1).isEmpty
    )
    fight.readInfo(1)
    XCTAssertEqual(fight.skillInfo, 1)
    XCTAssertEqual(
      fight.reachSays, "Out of sight"
    )
    XCTAssertFalse(fight.canUse)
  }

  /// A pillar out of reach: the foot says
  /// what its row would have said.
  func testPillarSaysWhy() throws {
    let pillar = Fight(stage: .breaking)
    pillar.place(Point(x: 300, y: 600))
    let wall = try XCTUnwrap(pillar.aimed)
    XCTAssertFalse(pillar.canUse)
    XCTAssertNotNil(pillar.reachSays)
    XCTAssertEqual(
      pillar.reachSays,
      pillar.preview(of: wall.target).first
    )
  }

  /// Reading a skill's Info keeps the
  /// skill, the target and the move
  /// planned; Back closes it, back to the
  /// list, then up a level.
  func testInfoChangesNothing() throws {
    let fight = Fight(stage: .planned)
    let aimed = try XCTUnwrap(fight.aimed)
    let ghost = fight.ghost
    fight.readInfo(1)
    XCTAssertEqual(fight.skillInfo, 1)
    XCTAssertEqual(fight.aimed, aimed)
    XCTAssertEqual(fight.chosen, 0)
    XCTAssertEqual(fight.ghost, ghost)
    fight.back()
    XCTAssertNil(fight.skillInfo)
    XCTAssertEqual(fight.aimed, aimed)
    XCTAssertEqual(fight.level, .skills)
    XCTAssertTrue(fight.canUse)
    fight.back()
    XCTAssertEqual(fight.level, .commands)
  }

  /// A new turn starts with the list,
  /// not the last unit's Info.
  func testNewTurnClosesInfo() {
    let fight = Fight(stage: .planned)
    fight.readInfo(1)
    fight.endTurn()
    XCTAssertNil(fight.skillInfo)
  }
}
