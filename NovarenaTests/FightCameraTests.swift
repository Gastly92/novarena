@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

/// The camera's centre, drags that grab
/// the ghost, opening cards, and what the
/// arena draws.
@MainActor
final class FightCameraTests: XCTestCase {
  /// The camera shows the unit on turn,
  /// where it's panned to until that unit
  /// moves, then the unit again; with
  /// nobody on turn, the arena's middle.
  func testCentre() throws {
    let fight = Fight(stage: .moving)
    let actor = try XCTUnwrap(fight.actor)
    XCTAssertEqual(fight.centre, actor.place)
    let spot = Point(x: 900, y: 500)
    fight.pan(to: spot)
    XCTAssertEqual(fight.centre, spot)
    fight.commit()
    let moved = try XCTUnwrap(fight.actor)
    XCTAssertNotEqual(moved.place, spot)
    XCTAssertEqual(fight.centre, moved.place)
    let end = Fight(stage: .end)
    XCTAssertNil(end.actor)
    XCTAssertEqual(
      end.centre, Point(x: 750, y: 400)
    )
  }

  /// While the matchup opens the battle,
  /// the camera keeps the arena's middle;
  /// once it closes, the unit on turn.
  func testOpening() throws {
    let fight = Fight(stage: .moving)
    fight.opening = true
    XCTAssertEqual(
      fight.centre, Point(x: 750, y: 400)
    )
    fight.open()
    XCTAssertFalse(fight.opening)
    let actor = try XCTUnwrap(fight.actor)
    XCTAssertEqual(fight.centre, actor.place)
    XCTAssertEqual(
      fight.motion.shots.last?.target,
      actor.place
    )
  }

  /// A fight opening on the matchup says
  /// so itself; building its screen again
  /// once it's closed (as a link's
  /// destination is) doesn't open it
  /// again (Dot's review).
  func testOpensOnce() {
    let fight = Fight(stage: .start)
      .onMatchup()
    XCTAssertTrue(fight.opening)
    fight.open()
    _ = BattleView(
      fight: fight, shown: .matchup
    )
    XCTAssertFalse(fight.opening)
  }

  /// A pan is forgotten once the camera
  /// follows the unit on turn again, and
  /// on a fresh start, so it can't come
  /// back when a unit stands there again.
  func testForgetsThePan() throws {
    let fight = Fight(stage: .moving)
    let spot = Point(x: 900, y: 500)
    fight.pan(to: spot)
    fight.restart()
    let actor = try XCTUnwrap(fight.actor)
    XCTAssertEqual(fight.centre, actor.place)
    fight.pan(to: spot)
    fight.moving = true
    fight.place(Point(x: 450, y: 200))
    fight.commit()
    XCTAssertNil(fight.panned)
  }

  /// A hold on a unit's circle opens its
  /// card, though it touches another unit
  /// listed first, within 30 cm of the
  /// spot held.
  func testInspectsTheUnitHeld() {
    let gerald: RuleSteward.Unit = .gerald
    let oswin: RuleSteward.Unit = .oswin
    let near = gerald.size.radius
    let far = oswin.size.radius
    let battle = Battle(
      party: [gerald, oswin],
      foes: [.ashka],
      places: [
        Point(x: 400, y: 200),
        Point(x: 400 + near + far, y: 200),
        Point(x: 1100, y: 600),
      ]
    )
    let fight = Fight(
      battle, settings: .manual
    )
    fight.inspect(at: Point(
      x: 400 + near + 5, y: 200
    ))
    XCTAssertEqual(fight.inspected, 1)
  }

  /// A drag grabs the ghost only while a
  /// move can be planned, from the unit on
  /// turn or its ghost (30 cm round them).
  func testGrabs() throws {
    let start = Fight()
    let actor = try XCTUnwrap(start.actor)
    XCTAssertFalse(start.grabs(actor.place))
    let moving = Fight(stage: .moving)
    let place = try XCTUnwrap(
      moving.actor?.place
    )
    let ghost = try XCTUnwrap(moving.ghost)
    XCTAssertTrue(moving.grabs(place))
    XCTAssertTrue(moving.grabs(ghost))
    XCTAssertTrue(moving.grabs(Point(
      x: ghost.x, y: ghost.y + 50
    )))
    XCTAssertFalse(
      moving.grabs(Point(x: 1400, y: 700))
    )
    start.moving = true
    XCTAssertFalse(
      start.grabs(Point(x: 1400, y: 700))
    )
  }

  /// A tap on a unit makes it the one
  /// Info opens; a long press on one opens
  /// its card, on nothing does nothing.
  func testInspect() {
    let fight = Fight()
    let ashka = fight.battle.units[2]
    fight.tap(ashka.place)
    XCTAssertEqual(fight.inspected, 2)
    XCTAssertFalse(fight.showsCard)
    fight.inspect(at: Point(x: 750, y: 790))
    XCTAssertFalse(fight.showsCard)
    let gerald = fight.battle.units[0]
    fight.inspect(at: gerald.place)
    XCTAssertEqual(fight.inspected, 0)
    XCTAssertTrue(fight.showsCard)
  }

  /// A pan on the commander's turn goes
  /// when the next turn begins: the
  /// camera's on the unit on turn (from
  /// 0.0.48). A pick forgets it too, and
  /// eases instead (from 0.0.54).
  func testTurnForgetsPan() {
    let fight = Fight(stage: .commanding)
    fight.pan(to: Point(x: 300, y: 300))
    fight.pick(0)
    XCTAssertNil(fight.panned)
    fight.pan(to: Point(x: 300, y: 300))
    XCTAssertNotNil(fight.panned)
    fight.command(.pass)
    XCTAssertNil(fight.panned)
  }

  /// Info opens the card of the unit last
  /// picked, else the one on turn, else
  /// the first.
  func testCard() {
    let fight = Fight(stage: .exposed)
    XCTAssertEqual(fight.card, 1)
    fight.select(2)
    fight.openCard()
    XCTAssertEqual(fight.card, 2)
    XCTAssertTrue(fight.showsCard)
    let end = Fight(stage: .end)
    XCTAssertEqual(end.card, 0)
  }

  /// What the arena draws: tokens, each
  /// unit's ring, the move's range and
  /// ghost, the skill's reach, walls and
  /// ground.
  func testDrawing() throws {
    let start = Fight().drawing
    XCTAssertEqual(start.width, 1500)
    XCTAssertEqual(start.tokens.count, 4)
    XCTAssertEqual(
      start.tokens[0].mark, .turn
    )
    XCTAssertNil(start.tokens[2].mark)
    XCTAssertTrue(start.range.isEmpty)
    XCTAssertNil(start.ghost)
    XCTAssertNil(start.reach)
    let moving = Fight(stage: .moving)
      .drawing
    XCTAssertFalse(moving.range.isEmpty)
    let ghost = try XCTUnwrap(moving.ghost)
    XCTAssertEqual(ghost.side, .party)
    XCTAssertFalse(ghost.route.isEmpty)
    let planned = Fight(stage: .planned)
      .drawing
    XCTAssertEqual(
      planned.tokens[2].mark, .reach
    )
    XCTAssertNotNil(planned.reach)
    let short = Fight(stage: .short).drawing
    XCTAssertEqual(
      short.tokens[3].mark, .missed
    )
    let walls = Fight(stage: .walled).drawing
    XCTAssertEqual(
      walls.walls.first?.left, 100
    )
    let towers = Fight(stage: .towers)
      .drawing
    XCTAssertFalse(towers.patches.isEmpty)
    let zones = Fight(stage: .zones).drawing
    let party = zones.zones.filter {
      $0.side == .party
    }
    XCTAssertFalse(party.isEmpty)
    let end = Fight(stage: .end).drawing
    XCTAssertTrue(
      end.tokens.contains { !$0.isUp }
    )
  }
}
