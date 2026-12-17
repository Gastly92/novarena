@testable import Novarena
import RuleSteward
import XCTest

/// Wait: choosing which way to face as
/// the turn ends (D4).
@MainActor
final class FightFacingTests: XCTestCase {
  /// Wait opens the facing: the arrow
  /// shows the nearest foe till a tap
  /// picks a spot; Back forgets it.
  func testChoosesWhereToFace() throws {
    let fight = Fight(stage: .start)
    let actor = try XCTUnwrap(fight.actor)
    fight.facing = true
    XCTAssertEqual(fight.level, .face)
    var after = fight.battle
    try after.act(Turn())
    XCTAssertEqual(
      fight.heading(of: actor),
      after.units[actor.id].facing
    )
    let spot = Point(x: 100, y: 700)
    fight.tap(spot)
    XCTAssertEqual(fight.faced, spot)
    let arrow = fight.drawing.tokens[
      actor.id
    ].facing
    sameWay(
      arrow,
      Point(
        x: spot.x - actor.place.x,
        y: spot.y - actor.place.y
      )
    )
    let foe = fight.battle.units[2]
    XCTAssertEqual(
      fight.heading(of: foe), foe.facing
    )
    fight.back()
    XCTAssertFalse(fight.facing)
    XCTAssertNil(fight.faced)
    XCTAssertEqual(fight.level, .commands)
  }

  /// A tap on a unit while choosing is
  /// the spot to face; Wait again ends
  /// the turn facing it.
  func testEndsFacingTheSpot() throws {
    let fight = Fight(stage: .start)
    let actor = try XCTUnwrap(fight.actor)
    let foe = fight.battle.units[3]
    fight.facing = true
    fight.tap(unit: foe.id, at: foe.place)
    XCTAssertEqual(fight.faced, foe.place)
    fight.endTurn()
    XCTAssertFalse(fight.facing)
    XCTAssertNil(fight.faced)
    sameWay(
      fight.battle.units[actor.id].facing,
      Point(
        x: foe.place.x - actor.place.x,
        y: foe.place.y - actor.place.y
      )
    )
  }

  /// `way` points along `step`: facings
  /// are kept as their smallest step.
  private func sameWay(
    _ way: Point,
    _ step: Point,
    line: UInt = #line
  ) {
    XCTAssertEqual(
      way.x * step.y - way.y * step.x,
      0,
      line: line
    )
    XCTAssertGreaterThan(
      way.x * step.x + way.y * step.y,
      0,
      line: line
    )
  }

  /// A fresh start forgets the facing.
  func testRestartForgets() {
    let fight = Fight(stage: .start)
    fight.facing = true
    fight.tap(Point(x: 100, y: 700))
    fight.restart()
    XCTAssertFalse(fight.facing)
    XCTAssertNil(fight.faced)
  }
}
