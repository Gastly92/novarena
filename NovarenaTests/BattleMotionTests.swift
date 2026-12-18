@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

@MainActor
final class BattleMotionTests: XCTestCase {
  func testMoveThenSwing() throws {
    let fight = Fight(stage: .planned)
    fight.target(2)
    let target = fight.battle.units[2]
    fight.use()
    let tracks = fight.drawing.motion.tracks
    let walk = try XCTUnwrap(
      tracks[0]?.first
    )
    let swing = try XCTUnwrap(
      tracks[0]?.last
    )
    let hit = try XCTUnwrap(
      tracks[2]?.last
    )
    XCTAssertEqual(walk.clip, .trot)
    XCTAssertEqual(swing.clip, .holyBlade)
    XCTAssertGreaterThanOrEqual(
      swing.began, walk.end
    )
    XCTAssertEqual(swing.goal, target.place)
    XCTAssertEqual(hit.clip, .recoil)
    XCTAssertEqual(hit.began, swing.began)
    fight.restart()
    XCTAssertTrue(
      fight.motion.tracks.isEmpty
    )
  }

  func testBlobAndRingPath() throws {
    let fight = Fight(stage: .foes)
    let id = try XCTUnwrap(fight.actor?.id)
    let tracks = fight.motion.tracks
    let leg = try XCTUnwrap(
      tracks[id]?.first
    )
    XCTAssertFalse(
      fight.drawing.knights.contains(id)
    )
    XCTAssertEqual(leg.clip, .trot)
    let pose = Pose(
      [leg],
      unit: id,
      foot: leg.goal,
      enemy: true,
      now: leg.began
    )
    XCTAssertEqual(
      pose.offset.x,
      Double(leg.from.x - leg.goal.x)
    )
    let landed = Pose(
      [leg],
      unit: id,
      foot: leg.goal,
      enemy: true,
      now: leg.end
    )
    XCTAssertEqual(landed.offset, .zero)
    XCTAssertEqual(landed.bounce, .zero)
    XCTAssertEqual(
      landed.heading, leg.heading
    )
  }

  func testTwins() throws {
    let fight = Fight(
      Battle(
        party: [.gerald],
        foes: [.gerald],
        places: [
          Point(x: 500, y: 400),
          Point(x: 575, y: 400),
        ]
      ),
      settings: .manual
    )
    XCTAssertEqual(
      fight.drawing.knights, [0, 1]
    )
    let id = try XCTUnwrap(fight.actor?.id)
    let other = 1 - id
    fight.take(.use(Action(0, on: other)))
    let tracks = fight.motion.tracks
    XCTAssertEqual(
      tracks[id]?.last?.clip, .holyBlade
    )
    XCTAssertEqual(
      tracks[other]?.last?.clip, .recoil
    )
  }

  func testWardedBodyguard() throws {
    var battle = Battle(
      party: [.ashka, .oswin],
      foes: [.gerald],
      places: [
        Point(x: 500, y: 400),
        Point(x: 500, y: 500),
        Point(x: 590, y: 400),
      ],
      commander: .party
    )
    // Gerald waits for the commander, then
    // Ashka and Oswin wait for Gerald.
    try battle.act(Turn())
    try battle.command(.ward(1))
    try battle.act(Turn())
    try battle.act(Turn())
    XCTAssertEqual(battle.next, 2)
    let fight = Fight(
      battle, settings: .manual
    )
    fight.take(.use(Action(0, on: 0)))
    let oswin = fight.battle.units[1]
    XCTAssertEqual(
      oswin.wards, Battle.wardHits - 1
    )
    let tracks = fight.motion.tracks
    let swing = try XCTUnwrap(
      tracks[2]?.last
    )
    XCTAssertEqual(swing.clip, .holyBlade)
    XCTAssertEqual(swing.goal, oswin.place)
    XCTAssertEqual(
      swing.radius, oswin.unit.size.radius
    )
    XCTAssertNil(tracks[0])
    XCTAssertNil(tracks[1])
  }

  func testFacingAndBounce() {
    let start = Point(x: 200, y: 300)
    let end = Point(x: 300, y: 300)
    let step = Beat(
      from: start, goal: end, began: 0
    )
    let trot = Pose(
      [step],
      unit: 0,
      foot: end,
      enemy: false,
      now: 0.1
    )
    XCTAssertEqual(trot.heading, .pi / 4)
    XCTAssertGreaterThan(trot.bounce.y, 0)
    let foe = Pose(
      [],
      unit: 1,
      foot: end,
      enemy: true,
      now: 1
    )
    XCTAssertEqual(foe.heading, 5 * .pi / 4)
    // At rest, the way the rules say it
    // faces (0.0.55's notes), not the way
    // it last walked.
    let turned = Pose(
      [step],
      unit: 0,
      foot: end,
      enemy: false,
      now: step.end,
      facing: Point(x: 0, y: 1)
    )
    XCTAssertEqual(
      turned.heading,
      3 * .pi / 4,
      accuracy: 0.0001
    )
  }

  /// The motion settles once its last
  /// walk and camera move have played;
  /// a party unit playing itself is
  /// followed as a foe is.
  func testSettlesAndFollows() throws {
    var motion = BattleMotion()
    XCTAssertEqual(motion.settles, 0)
    let old = Fight(stage: .start).battle
    var new = old
    let id = try XCTUnwrap(old.next)
    let goal = Point(
      x: old.units[id].place.x + 100,
      y: old.units[id].place.y
    )
    try new.move(to: goal)
    motion.walk(
      from: old, to: new, follows: true
    )
    let walk = try XCTUnwrap(
      motion.tracks[id]?.last
    )
    XCTAssertEqual(motion.settles, walk.end)
    XCTAssertEqual(
      motion.shots.last?.follows, true
    )
  }
}
