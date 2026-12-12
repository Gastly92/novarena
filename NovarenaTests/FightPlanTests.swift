@testable import Novarena
import RuleSteward
import XCTest

/// A skill planned like a move: used when
/// asked, or when the turn ends.
@MainActor
final class FightPlanTests: XCTestCase {
  /// A plan is used when the turn ends,
  /// unless it no longer reaches; picking
  /// another skill drops it, and with
  /// none, using does nothing.
  func testPlans() {
    let ends = Fight(stage: .planned)
    XCTAssertTrue(ends.canUse)
    let line = Event.uses(
      "Gerald",
      "Holy Blade",
      target: "Ashka"
    )
    let before = ends.battle.log
      .filter { $0 == line }.count
    ends.endTurn()
    let after = ends.battle.log
      .filter { $0 == line }.count
    XCTAssertEqual(after, before + 1)
    let away = Fight(stage: .planned)
    away.undo()
    XCTAssertFalse(away.canUse)
    away.use()
    XCTAssertFalse(away.battle.hasActed)
    away.choose(1)
    XCTAssertNil(away.aimed)
    let kept = Fight(stage: .planned)
    kept.cancel()
    XCTAssertNil(kept.aimed)
    XCTAssertEqual(kept.chosen, 0)
    XCTAssertNotNil(kept.ghost)
    let uses = kept.battle.log
      .filter { $0 == line }.count
    kept.endTurn()
    let used = kept.battle.log
      .filter { $0 == line }.count
    XCTAssertEqual(used, uses)
    let none = Fight()
    XCTAssertFalse(none.canUse)
    none.use()
    XCTAssertTrue(none.battle.log.isEmpty)
  }

  /// Without a movement pool a unit can't
  /// move; a pool with no measure counts in
  /// steps.
  func testMoveStatus() {
    let none = Fight.moveStatus(
      nil, left: 0, planned: nil
    )
    XCTAssertEqual(none, "Can't move")
    let plain = Pool(.movement, maximum: 300)
    let status = Fight.moveStatus(
      plain, left: 100, planned: nil
    )
    let steps = Measure.step.says(100)
    XCTAssertTrue(status.hasPrefix(steps))
  }

  /// Backing away moves the planned spot to
  /// the edge of the planned skill's reach,
  /// on the line through the planned spot
  /// (from 0.0.32), still planned and in
  /// reach; with no plan, nothing moves.
  func testBacksAway() {
    let fight = Fight(stage: .planned)
    let plan = fight.aimed
    let edge = fight.battle.standoff(
      on: 2, with: 0, from: fight.ghost
    )
    fight.backAway()
    XCTAssertEqual(fight.ghost, edge)
    XCTAssertEqual(fight.aimed, plan)
    XCTAssertTrue(fight.canUse)
    let none = Fight()
    none.backAway()
    XCTAssertNil(none.ghost)
  }

  /// Maren unhurt, with Grace picked:
  /// her row says there's nothing to mend;
  /// a foe's says nothing. She can still
  /// pick herself (from 0.0.47).
  func testNothingToMend() {
    let battle = Battle(
      party: [.maren],
      foes: [.ashka]
    )
    let fight = Fight(
      battle,
      settings: .manual
    )
    fight.choose(2)
    XCTAssertEqual(
      fight.preview(of: 0),
      ["Nothing to mend"]
    )
    XCTAssertEqual(fight.preview(of: 1), [])
    fight.select(0)
    XCTAssertEqual(fight.picked?.id, 0)
    XCTAssertEqual(fight.targets.last, 0)
    fight.choose(0)
    XCTAssertEqual(fight.preview(of: 0), [])
  }

  /// Isolde's Chill Touch planned on Wren
  /// from beside her: backing away can
  /// move (to where she stands, at the
  /// edge), then can't, nor from 2 cm
  /// past the edge each way (less than
  /// the tenth of a step the screen
  /// shows); with no plan, it can't.
  func testCanBackAway() throws {
    let fight = Fight(stage: .dodging)
    fight.target(3)
    XCTAssertTrue(fight.canBackAway)
    fight.backAway()
    XCTAssertFalse(fight.canBackAway)
    let edge = try XCTUnwrap(
      fight.ghost ?? fight.actor?.place
    )
    let wren = fight.battle.units[3].place
    fight.place(Point(
      x: edge.x + (edge.x - wren.x).signum()
        * 2,
      y: edge.y + (edge.y - wren.y).signum()
        * 2
    ))
    XCTAssertNotNil(fight.ghost)
    XCTAssertFalse(fight.canBackAway)
    XCTAssertFalse(Fight().canBackAway)
  }

  /// Among the pillars, the walk planned
  /// past one goes round it: a corner on
  /// the way, from Gerald to the plan;
  /// with no plan, no route.
  func testRoute() {
    let fight = Fight(stage: .walled)
    let route = fight.route
    XCTAssertGreaterThan(route.count, 2)
    XCTAssertEqual(
      route.first, fight.actor?.place
    )
    XCTAssertEqual(route.last, fight.ghost)
    XCTAssertEqual(Fight().route, [])
  }

  /// Among the pillars, Hilt of Dawn
  /// aimed at the top left one: it says
  /// what it
  /// would do, and used, chips it; a tap
  /// on a pillar with a skill picked aims
  /// at it.
  func testBreaksAWall() {
    let fight = Fight(stage: .breaking)
    let wall = fight.battle.target(wall: 0)
    XCTAssertEqual(
      fight.aimed, Action(2, on: wall)
    )
    XCTAssertTrue(fight.canUse)
    let says = fight.preview(of: wall).first
    XCTAssertEqual(
      says?.hasPrefix("Pillar −"), true
    )
    fight.use()
    let left = fight.battle.arena.walls[0]
      .left
    XCTAssertLessThan(left, 4500)
    let hit = """
      Gerald: Hilt of Dawn → Pillar
      """
    XCTAssertTrue(fight.latest.contains(hit))
    let tapped = Fight(stage: .breaking)
    tapped.cancel()
    tapped.tap(Point(x: 600, y: 200))
    XCTAssertEqual(
      tapped.aimed, Action(2, on: wall)
    )
  }

  /// A wall of 1 point beside Gerald: his
  /// Hilt of Dawn would break it.
  func testWallBreaks() {
    let wall = Wall(
      x: 450,
      y: 350,
      width: 100,
      height: 100,
      points: 1
    )
    let battle = Battle(
      party: [.gerald],
      foes: [.ashka],
      arena: Arena(
        width: 1500,
        height: 800,
        walls: [wall]
      ),
      places: [
        Point(x: 400, y: 400),
        Point(x: 1100, y: 400),
      ]
    )
    let fight = Fight(
      battle,
      settings: .manual
    )
    fight.choose(2)
    XCTAssertEqual(
      fight.preview(of: 2),
      ["Wall −1, 0 left", "Breaks"]
    )
  }

  /// A pillar between Ashka and Oswin, in
  /// her Brimstone Comet's range: out of
  /// sight, so she can't aim it there.
  func testOutOfSight() {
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
      battle,
      settings: .manual
    )
    fight.choose(1)
    XCTAssertEqual(
      fight.preview(of: 1), ["Out of sight"]
    )
    XCTAssertFalse(fight.inReach(1))
  }

  /// After Holy Blade on Ashka, picking
  /// Hilt of Dawn aims it at her again;
  /// fought again from the start, a pick
  /// aims at nobody.
  func testAimsAtTheLastTarget() {
    let fight = Fight(stage: .planned)
    fight.use()
    fight.choose(2)
    XCTAssertEqual(
      fight.aimed, Action(2, on: 2)
    )
    fight.restart()
    fight.choose(0)
    XCTAssertNil(fight.aimed)
  }

  /// Picking the picked skill again unpicks
  /// it, and its plan.
  func testUnpicks() {
    let fight = Fight(stage: .planned)
    fight.choose(0)
    XCTAssertNil(fight.chosen)
    XCTAssertNil(fight.aimed)
  }

  /// Gerald walks 346 of his 350 cm: the 4
  /// cm over, under a tenth of a step, are
  /// spent too, so a tap plans nothing.
  func testCrumbsOfMovement() {
    let fight = Fight()
    fight.moving = true
    fight.place(Point(x: 746, y: 200))
    XCTAssertEqual(fight.planned, 350)
    fight.commit()
    XCTAssertEqual(fight.moveLeft, 0)
    fight.tap(Point(x: 746, y: 400))
    XCTAssertNil(fight.ghost)
  }
}
