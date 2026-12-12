@testable import Novarena
import RuleSteward
import XCTest

/// The turn card's tree: its levels, Back,
/// the unit picked and Status.
@MainActor
final class FightCardTests: XCTestCase {
  /// A turn opens on its commands; Skills
  /// opens the skills, Back closes them,
  /// and a skill picked opens them too.
  /// The arena holds still while they're
  /// open, and on the commander's turn.
  func testSkills() {
    let fight = Fight()
    XCTAssertEqual(fight.level, .commands)
    XCTAssertFalse(fight.holdsArena)
    fight.showsSkills = true
    XCTAssertEqual(fight.level, .skills)
    XCTAssertTrue(fight.holdsArena)
    fight.back()
    XCTAssertEqual(fight.level, .commands)
    fight.choose(0)
    XCTAssertEqual(fight.level, .skills)
    let orders = Fight(stage: .commanding)
    XCTAssertEqual(orders.level, .commands)
    XCTAssertTrue(orders.holdsArena)
  }

  /// Back from a skill planned unpicks it
  /// and closes the skills.
  func testBackUnpicks() {
    let fight = Fight(stage: .planned)
    XCTAssertEqual(fight.level, .skills)
    fight.back()
    XCTAssertNil(fight.chosen)
    XCTAssertNil(fight.aimed)
    XCTAssertEqual(fight.level, .commands)
  }

  /// Back from the move keeps the move
  /// planned; Commit walks it and goes
  /// back to the commands too.
  func testMove() {
    let fight = Fight(stage: .moving)
    XCTAssertEqual(fight.level, .move)
    fight.back()
    XCTAssertEqual(fight.level, .commands)
    XCTAssertNotNil(fight.ghost)
    fight.moving = true
    fight.commit()
    XCTAssertEqual(fight.level, .commands)
    XCTAssertNil(fight.ghost)
  }

  /// A skill used leaves the skills open
  /// (`FightTests.testActs`), unless none
  /// is left: Holy Blade and the Hilt of
  /// Dawn used, they close. The turn's
  /// end closes them too.
  func testClosesTheSkills() {
    let fight = Fight(stage: .acted)
    XCTAssertEqual(fight.level, .commands)
    fight.showsSkills = true
    fight.endTurn()
    XCTAssertFalse(fight.showsSkills)
  }

  /// Back from a skill aimed out of reach
  /// forgets the walk the aim planned,
  /// and keeps a move planned by hand.
  func testBackForgetsTheWalk() {
    let fight = Fight(stage: .aiming)
    fight.aim(at: 2)
    XCTAssertNotNil(fight.ghost)
    fight.back()
    XCTAssertNil(fight.ghost)
    let planned = Fight(stage: .planned)
    let spot = planned.ghost
    XCTAssertNotNil(spot)
    planned.back()
    XCTAssertEqual(planned.ghost, spot)
  }

  /// A unit picked on a foe's turn is
  /// named on the card too.
  func testPickedOnAFoesTurn() {
    let fight = Fight(stage: .foes)
    XCTAssertTrue(fight.isFoesTurn)
    fight.select(0)
    XCTAssertEqual(fight.picked?.id, 0)
  }

  /// On the commander's turn no unit is
  /// on turn: the head of the queue,
  /// picked, is named too.
  func testPickedOnCommand() throws {
    let fight = Fight(stage: .commanding)
    XCTAssertTrue(fight.isCommanding)
    let head = try XCTUnwrap(fight.actor)
    fight.select(head.id)
    XCTAssertEqual(fight.picked?.id, head.id)
  }

  /// The card names the unit picked, the
  /// one on turn too, though the move
  /// doesn't walk toward it.
  func testPicked() throws {
    let fight = Fight(stage: .short)
    XCTAssertEqual(fight.picked?.id, 3)
    XCTAssertEqual(fight.approached?.id, 3)
    let actor = try XCTUnwrap(fight.actor)
    fight.select(actor.id)
    XCTAssertEqual(
      fight.picked?.id, actor.id
    )
    XCTAssertNil(fight.approached)
    XCTAssertNil(fight.closeSpot)
  }

  /// Status opens the card of the unit on
  /// turn, keeping the unit picked, whose
  /// card Info opens after; with nobody
  /// on turn, nothing.
  func testStatus() throws {
    let fight = Fight(stage: .short)
    fight.status()
    let actor = try XCTUnwrap(fight.actor)
    XCTAssertTrue(fight.showsCard)
    XCTAssertEqual(fight.card, actor.id)
    XCTAssertEqual(fight.picked?.id, 3)
    fight.showsCard = false
    fight.openCard()
    XCTAssertEqual(fight.card, 3)
    XCTAssertTrue(fight.showsCard)
    let end = Fight(stage: .end)
    end.status()
    XCTAssertFalse(end.showsCard)
  }
}
