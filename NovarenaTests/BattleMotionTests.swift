@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

@MainActor
final class BattleMotionTests: XCTestCase {
  func testLightDuration() throws {
    let model = try XCTUnwrap(
      ArtCatalog.shared.pack("gerald")?.model
    )
    let clips: [Rig.Clip] = [
      .swing, .thrust, .hilt,
    ]
    for clip in clips {
      let end = Rig.impact + Int(
        (30 * clip.speed).rounded(.up)
      )
      XCTAssertFalse(
        model.sigil(end - 1, clip).isEmpty
      )
      XCTAssertTrue(
        model.sigil(end, clip).isEmpty
      )
    }
  }

  func testRearHitKeepsFacing() {
    let foot = Point(x: 100, y: 0)
    let way = Point(x: 1, y: 0)
    var hit = Beat(
      from: foot,
      goal: Point(x: 0, y: 0),
      began: 1
    )
    hit.facing = way
    hit.clip = .recoil
    func pose(_ time: Double) -> Pose {
      Pose(
        [hit],
        unit: 1,
        foot: foot,
        enemy: true,
        now: time,
        facing: way
      )
    }
    for time in [0, 1, 1.75, hit.end] {
      XCTAssertEqual(
        pose(time).heading, Pose.way(way)
      )
    }
    XCTAssertGreaterThan(
      pose(1.75).bounce.x, 0
    )
  }
}

extension BattleMotionTests {
  func testBattleReach() throws {
    let model = try XCTUnwrap(
      ArtCatalog.shared.pack("gerald")?.model
    )
    let start = Point(x: 0, y: 0)
    let clips: [Rig.Clip] = [
      .swing, .thrust, .hilt,
    ]
    for clip in clips {
      func step(_ gap: Int) -> Double {
        var beat = Beat(
          from: start,
          goal: Point(x: gap, y: 0),
          began: 0
        )
        beat.clip = clip
        beat.radius = Size.small.radius
        beat.pace = clip.speed
        let time = Double(Rig.impact) + 0.5
        let pose = Pose(
          [beat],
          unit: 0,
          foot: start,
          enemy: false,
          now: time / Double(Rig.rate)
            / beat.pace
        )
        return pose.drive(model).x
          / sin(pose.heading)
      }
      let base = Double(
        model.drive(Rig.impact, clip)
      ) * 50 / 3.3
      checkReach(step, base)
    }
  }

  private func checkReach(
    _ step: (Int) -> Double, _ base: Double
  ) {
    XCTAssertEqual(
      step(62), base, accuracy: 0.001
    )
    XCTAssertEqual(
      step(92), base + 30, accuracy: 0.001
    )
    XCTAssertEqual(
      step(120), base + 40, accuracy: 0.001
    )
  }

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
    XCTAssertEqual(swing.clip, .swing)
    XCTAssertGreaterThanOrEqual(
      swing.began, walk.end
    )
    XCTAssertEqual(swing.goal, target.place)
    XCTAssertEqual(hit.clip, .recoil)
    XCTAssertEqual(hit.facing, target.facing)
    XCTAssertEqual(hit.began, swing.began)
    fight.restart()
    XCTAssertTrue(
      fight.motion.tracks.isEmpty
    )
  }

  func testRingPath() throws {
    let fight = Fight(stage: .foes)
    let id = try XCTUnwrap(fight.actor?.id)
    let tracks = fight.motion.tracks
    let leg = try XCTUnwrap(
      tracks[id]?.first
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
      fight.drawing.models,
      [0: "gerald", 1: "gerald"]
    )
    let id = try XCTUnwrap(fight.actor?.id)
    let other = 1 - id
    fight.take(.use(Action(0, on: other)))
    let tracks = fight.motion.tracks
    XCTAssertEqual(
      tracks[id]?.last?.clip, .swing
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
    XCTAssertEqual(swing.clip, .swing)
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
    let fight = Fight(stage: .start)
    try checkRematch(fight, .fast, 2)
    try checkRematch(fight, .medium, 1)
  }

  private func checkRematch(
    _ fight: Fight,
    _ speed: Settings.Speed,
    _ pace: Double
  ) throws {
    fight.settings.speed = speed
    fight.restart()
    var motion = fight.motion
    XCTAssertTrue(motion.tracks.isEmpty)
    let old = fight.battle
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
    XCTAssertEqual(walk.pace, pace)
    XCTAssertEqual(
      motion.shots.last?.pace, pace
    )
    XCTAssertEqual(
      motion.shots.last?.end, walk.end
    )
    XCTAssertEqual(motion.settles, walk.end)
    XCTAssertEqual(
      motion.shots.last?.follows, true
    )
  }

  func testFocusSpeed() throws {
    var motion = BattleMotion()
    XCTAssertEqual(motion.settles, 0)
    let goal = Point(x: 50, y: 100)
    motion.fast = true
    motion.focus(goal)
    let quick = try XCTUnwrap(
      motion.shots.last
    )
    motion.fast = false
    motion.focus(goal)
    let normal = try XCTUnwrap(
      motion.shots.last
    )
    XCTAssertEqual(
      quick.end - quick.began,
      0.2,
      accuracy: 0.0001
    )
    XCTAssertEqual(
      normal.end - normal.began,
      0.4,
      accuracy: 0.0001
    )
  }
}
