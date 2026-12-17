@testable import Novarena
import RuleSteward
import XCTest

@MainActor
final class FightTests: XCTestCase {
  func testStartsOnGeraldsTurn() {
    let fight = Fight()
    let names = fight.queue.map(\.unit.name)
    let order = [
      "Gerald", "Ashka",
      "Kestrel-9", "Oswin",
    ]
    XCTAssertEqual(names, order)
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertNil(fight.chosen)
    XCTAssertNil(fight.ghost)
    XCTAssertFalse(fight.moving)
    XCTAssertEqual(fight.moveLeft, 350)
    XCTAssertNil(fight.outcome)
    let foes = fight.units(.foes)
    XCTAssertEqual(foes.map(\.id), [2, 3])
  }

  /// A planned move can go anywhere Gerald
  /// can reach, and be undone;
  /// a spot out of reach plans the edge of
  /// his range on the way (round
  /// Kestrel-9, in the way); his own spot
  /// clears the plan.
  func testPlansAMove() {
    let fight = Fight(stage: .moving)
    let spot = Point(x: 450, y: 200)
    XCTAssertEqual(fight.ghost, spot)
    XCTAssertEqual(fight.planned, 50)
    XCTAssertFalse(fight.queueAfter.isEmpty)
    fight.place(Point(x: 1150, y: 700))
    XCTAssertEqual(
      fight.ghost, Point(x: 678, y: 411)
    )
    XCTAssertEqual(fight.planned, 350)
    fight.place(Point(x: 400, y: 200))
    XCTAssertNil(fight.ghost)
    XCTAssertNil(fight.planned)
    fight.place(Point(x: 400, y: 210))
    XCTAssertEqual(
      fight.ghost, Point(x: 400, y: 210)
    )
    fight.undo()
    XCTAssertNil(fight.ghost)
    let waiting = fight.queueAfter
      .map(\.unit.name)
    let want = [
      "Ashka", "Kestrel-9", "Oswin",
      "Gerald",
    ]
    XCTAssertEqual(waiting, want)
  }

  /// Committing walks the plan, which then
  /// can't be undone; ending the turn
  /// brings Ashka's turn, played through
  /// to Oswin's.
  func testCommitsThenEnds() {
    let fight = Fight(stage: .moving)
    fight.commit()
    XCTAssertNil(fight.ghost)
    XCTAssertEqual(fight.moveLeft, 300)
    let moved = "Gerald moves to (450, 200)"
    XCTAssertTrue(
      fight.latest.contains(moved)
    )
    fight.commit()
    XCTAssertEqual(fight.moveLeft, 300)
    fight.endTurn()
    XCTAssertEqual(fight.actor?.id, 2)
    XCTAssertTrue(fight.isFoesTurn)
    fight.skip()
    XCTAssertEqual(fight.actor?.id, 1)
    XCTAssertFalse(fight.moving)
  }

  /// From the planned spot, Holy Blade
  /// reaches Ashka (1000 × 120% = 1200,
  /// at 93% 1116, off her 4200-point hide
  /// to 3084, shown in percent for a foe)
  /// but not
  /// Kestrel-9; an ally is no target.
  func testPlannedSpot() {
    let fight = Fight(stage: .planned)
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertTrue(fight.inReach(2))
    XCTAssertFalse(fight.inReach(3))
    XCTAssertEqual(
      fight.preview(of: 2),
      ["Ember Hide −27%, 73% left"]
    )
    XCTAssertEqual(
      fight.preview(of: 3), ["Out of reach"]
    )
    XCTAssertTrue(
      fight.preview(of: 1).isEmpty
    )
    let now = fight.queue.map(\.id)
    let after = fight.queueAfter.map(\.id)
    XCTAssertEqual(now.first, 0)
    XCTAssertNotEqual(after, now)
  }

  /// A foe out of reach is planned, but
  /// can't be used on (no walk this turn
  /// gets there); one in reach, tapped in
  /// the arena, is planned, then hit after
  /// the walk once used, the skills
  /// staying open. Then the Hilt of Dawn
  /// bonus, after which none is left: the
  /// skills close.
  func testActs() {
    let fight = Fight(stage: .planned)
    fight.showsSkills = true
    let count = fight.battle.log.count
    fight.target(3)
    XCTAssertEqual(
      fight.aimed, Action(0, on: 3)
    )
    XCTAssertFalse(fight.canUse)
    let far = fight.reachSays ?? ""
    XCTAssertTrue(
      far.hasPrefix("Out of reach this turn")
    )
    fight.use()
    XCTAssertEqual(
      fight.battle.log.count, count
    )
    XCTAssertEqual(fight.chosen, 0)
    let ashka = fight.battle.units[2]
    fight.tap(ashka.place)
    XCTAssertNotNil(fight.aimed)
    fight.use()
    XCTAssertNil(fight.aimed)
    XCTAssertNil(fight.chosen)
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.battle.hasActed)
    XCTAssertFalse(fight.battle.canUse(0))
    XCTAssertTrue(fight.showsSkills)
    fight.choose(2)
    fight.target(2)
    fight.use()
    XCTAssertFalse(fight.battle.canUse(2))
    XCTAssertFalse(fight.showsSkills)
    XCTAssertEqual(fight.level, .commands)
    let hit = "Gerald: Holy Blade → Ashka"
    XCTAssertTrue(fight.latest.contains(hit))
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertFalse(fight.queueAfter.isEmpty)
  }

  /// The acted stage: Holy Blade and the
  /// Hilt of Dawn done, the turn to end.
  func testActedStage() {
    let fight = Fight(stage: .acted)
    XCTAssertFalse(fight.battle.canUse(2))
    XCTAssertTrue(fight.battle.hasActed)
    fight.endTurn()
    XCTAssertTrue(fight.isFoesTurn)
    fight.skip()
    XCTAssertEqual(fight.actor?.side, .party)
    XCTAssertFalse(fight.battle.hasActed)
  }

  /// Taps: on Gerald clears the plan, on
  /// empty ground plans a move there (on
  /// another unit, see
  /// `FightPlanTests.testWatchesByTapping`).
  func testTaps() {
    let fight = Fight(stage: .moving)
    fight.tap(Point(x: 410, y: 210))
    XCTAssertNil(fight.ghost)
    fight.tap(Point(x: 450, y: 300))
    XCTAssertEqual(
      fight.ghost, Point(x: 450, y: 300)
    )
  }

  /// The plan's line: in reach from the
  /// planned spot; from where Gerald
  /// stands, out of reach by so much,
  /// though a walk this turn gets there;
  /// for a pillar out of reach, what its
  /// row would say; nothing without a
  /// plan.
  func testReachSays() throws {
    let fight = Fight(stage: .planned)
    XCTAssertEqual(
      fight.reachSays, "In reach"
    )
    fight.undo()
    let near = fight.reachSays ?? ""
    XCTAssertTrue(
      near.hasPrefix("Out of reach: ")
    )
    let pillar = Fight(stage: .breaking)
    pillar.place(Point(x: 300, y: 600))
    let wall = try XCTUnwrap(pillar.aimed)
    XCTAssertEqual(
      pillar.reachSays,
      pillar.preview(of: wall.target).first
    )
    XCTAssertNotNil(pillar.reachSays)
    XCTAssertNil(Fight().reachSays)
  }

  /// Tapping a foe before picking does
  /// nothing.
  func testTargetNeedsASkill() {
    let fight = Fight()
    fight.target(2)
    XCTAssertTrue(fight.battle.log.isEmpty)
  }

  /// A skill the unit on turn hasn't
  /// previews nothing: after Wait, a row
  /// of Gerald's skill list drawn once
  /// more asked for Ashka's third skill,
  /// out of range, and crashed the app.
  func testPreviewsOnlyOwnSkills() {
    let fight = Fight()
    fight.endTurn()
    let count = fight.actor?.unit
      .abilities.count ?? 0
    XCTAssertEqual(
      fight.skillPreview(count), []
    )
  }

  func testStagesForTheScreens() {
    let aiming = Fight(stage: .aiming)
    XCTAssertEqual(aiming.chosen, 0)
    let short = Fight(stage: .short)
    XCTAssertEqual(
      short.aimed, Action(1, on: 3)
    )
    XCTAssertFalse(short.canUse)
    let middle = Fight(stage: .middle)
    let tick = middle.battle.tick
    XCTAssertGreaterThan(tick, 0)
    let side = middle.actor?.side
    XCTAssertEqual(side, .party)
    let end = Fight(stage: .end)
    let won = "The party wins"
    XCTAssertEqual(end.outcome, won)
    XCTAssertNil(end.actor)
  }

  /// Once it's over, taps do
  /// nothing and nothing is planned.
  func testOverIgnoresTouches() {
    let fight = Fight(stage: .end)
    fight.tap(Point(x: 450, y: 200))
    XCTAssertNil(fight.ghost)
    fight.choose(0)
    XCTAssertTrue(fight.queueAfter.isEmpty)
  }

  func testRestartGoesBackToTheStart() {
    let fight = Fight(stage: .acted)
    fight.restart()
    XCTAssertNil(fight.outcome)
    XCTAssertTrue(fight.battle.log.isEmpty)
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertFalse(fight.moving)
  }

  /// Maren's Grace (500 × 120% = 600, by
  /// half on metal) can only go on an
  /// ally it can mend: Gerald, his plate
  /// at 841, or Maren herself, not a foe.
  /// Tapping him in the arena plans it;
  /// using it heals him to 1141, and the
  /// skills stay open for her Sanctified
  /// Mace.
  func testHeals() {
    let fight = Fight(stage: .healing)
    XCTAssertEqual(fight.actor?.id, 1)
    XCTAssertEqual(
      fight.preview(of: 0),
      ["Plate +300: 841 → 1,141 of 2,860"]
    )
    let foe = fight.preview(of: 2)
    XCTAssertTrue(foe.isEmpty)
    XCTAssertTrue(fight.canAim(at: 0))
    XCTAssertTrue(fight.canAim(at: 1))
    XCTAssertFalse(fight.canAim(at: 2))
    XCTAssertTrue(fight.inReach(0))
    fight.tap(fight.battle.units[0].place)
    fight.use()
    XCTAssertEqual(
      fight.battle.units[0].layers,
      [1141, 2310]
    )
    XCTAssertNil(fight.chosen)
  }

  /// An attack can be aimed at a foe out
  /// of reach, not at an ally; nothing
  /// can be aimed with no skill picked.
  func testAims() {
    let aiming = Fight(stage: .aiming)
    XCTAssertTrue(aiming.canAim(at: 2))
    XCTAssertFalse(aiming.inReach(2))
    XCTAssertFalse(aiming.canAim(at: 1))
    XCTAssertFalse(Fight().canAim(at: 2))
  }

  /// A fight between any units starts at
  /// the party's first turn, and starts
  /// again with the same units.
  func testAnyUnits() {
    let fight = Fight(
      party: [.maren],
      foes: [.oswin, .oswin]
    )
    XCTAssertEqual(
      fight.units(.foes).map(\.unit.name),
      ["Oswin", "Oswin"]
    )
    XCTAssertEqual(fight.actor?.side, .party)
    fight.restart()
    XCTAssertEqual(
      fight.units(.party).map(\.unit.name),
      ["Maren"]
    )
  }
}
