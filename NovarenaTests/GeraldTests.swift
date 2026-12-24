@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

@MainActor
final class GeraldTests: XCTestCase {
  private func duel(
    _ skills: [Ability]
  ) -> Fight {
    let base = RuleSteward.Unit.gerald
    let knight = RuleSteward.Unit(
      "Renamed",
      kind: base.kind,
      stats: base.stats,
      layers: base.layers,
      abilities: skills,
      contentID: base.contentID,
      size: base.size,
      pools: base.pools
    )
    return Fight(
      Battle(
        party: [knight],
        foes: [knight],
        places: [
          Point(x: 500, y: 400),
          Point(x: 575, y: 400),
        ]
      ),
      settings: .manual
    )
  }

  func testOakPortrait() throws {
    let skills = RuleSteward.Unit.gerald
      .abilities
    let pair = duel(skills).battle.units
    let sheet = try XCTUnwrap(
      pair[0].sheet?.cgImage
    )
    XCTAssertEqual(sheet.width, 576)
    XCTAssertEqual(sheet.height, 288)
    XCTAssertNotNil(pair[1].sheet)
    XCTAssertNil(ArtCatalog.portrait(nil))
  }

  private func knight() throws -> Rig {
    try XCTUnwrap(
      ArtCatalog.shared.pack("gerald")?.model
    )
  }

  func testReorderedSkills() throws {
    let skills = RuleSteward.Unit.gerald
      .abilities
    let clips: [Rig.Clip] = [
      .hilt, .thrust, .swing,
    ]
    for (slot, clip) in clips.enumerated() {
      let fight = duel(
        Array(skills.prefix(3).reversed())
      )
      let id = try XCTUnwrap(fight.actor?.id)
      let foe = 1 - id
      fight.take(.use(Action(slot, on: foe)))
      let tracks = fight.motion.tracks
      let beat = try XCTUnwrap(
        tracks[id]?.first
      )
      XCTAssertEqual(beat.clip, clip)
      XCTAssertEqual(
        tracks[foe]?.first?.end, beat.end
      )
      XCTAssertEqual(
        tracks[foe]?.first?.clip, .recoil
      )
    }
  }

  func testUnboundSkillAndFall() throws {
    // Even the old display name must not
    // select a swing without a binding.
    let fight = duel([
      Ability(
        "Holy Blade",
        power: 50_000,
        kind: .slash,
        discipline: .blades,
        contentID: "gerald.future",
        pierces: true
      ),
    ])
    let id = try XCTUnwrap(fight.actor?.id)
    let foe = 1 - id
    fight.take(.use(Action(0, on: foe)))
    let tracks = fight.motion.tracks
    XCTAssertNil(tracks[id])
    XCTAssertEqual(tracks[foe]?.count, 1)
    let beat = try XCTUnwrap(
      tracks[foe]?.last
    )
    XCTAssertEqual(beat.clip, .down)
    XCTAssertEqual(beat.firstFrame, 31)
    let held = Pose(
      [],
      unit: foe,
      foot: beat.from,
      enemy: true,
      now: beat.end,
      down: true
    )
    XCTAssertEqual(held.clip, .down)
    XCTAssertEqual(
      held.frame, Rig.frames - 1
    )
  }

  func testPlayground() throws {
    let model = try knight()
    var play = Playback()
    play.mode = 4
    XCTAssertEqual(play.clip(0), .thrust)
    play.mode = 5
    play.reversed = true
    XCTAssertEqual(play.clip(1), .hilt)
    play.mode = 6
    XCTAssertEqual(play.clip(0), .down)
    for clip in [Rig.Clip.thrust, .hilt] {
      XCTAssertEqual(
        model.sample(31, clip).count, 128
      )
      XCTAssertFalse(
        model.flash(31, clip).isEmpty
      )
      XCTAssertTrue(
        model.flash(0, clip).isEmpty
      )
    }
  }
}

extension GeraldTests {
  func testWeaponSeals() throws {
    let model = try knight()
    let attacks: [Rig.Clip] = [
      .swing, .thrust, .hilt,
    ]
    var styles = Set<SIMD4<Float>>()
    for clip in attacks {
      let hit = model.sigil(31, clip)
      XCTAssertEqual(hit.count, 3)
      styles.insert(hit[1])
      XCTAssertEqual(
        hit.last,
        model.sigil(38, clip).last
      )
      XCTAssertEqual(
        hit.first,
        model.sigil(38, clip).first
      )
      XCTAssertNotEqual(
        hit.first,
        model.sigil(18, clip).first
      )
      XCTAssertTrue(
        model.sigil(7, clip).isEmpty
      )
      XCTAssertTrue(
        model.sigil(55, clip).isEmpty
      )
    }
    XCTAssertEqual(styles.count, 3)
    XCTAssertTrue(
      model.sigil(31, .idle).isEmpty
    )
  }

  func testThrustFollowsSword() throws {
    let model = try knight()
    for frame in [19, 26, 31] {
      let seal = model.sigil(frame, .thrust)
      let flash = model.flash(frame, .thrust)
      let axis = try XCTUnwrap(seal.last)
      let ray = flash[0] - seal[0]
      XCTAssertEqual(axis.w, 0)
      XCTAssertGreaterThan(abs(axis.x), 0.01)
      let scale = ray.y / axis.y
      XCTAssertGreaterThan(scale, 0)
      XCTAssertEqual(
        ray.x,
        axis.x * scale,
        accuracy: 0.001
      )
      XCTAssertEqual(
        ray.z,
        axis.z * scale,
        accuracy: 0.001
      )
    }
  }

  func testHeldDirection() {
    let foot = Point(x: 100, y: 200)
    let facing = Point(x: 0, y: 1)
    var fall = Beat(
      from: foot,
      goal: Point(x: 200, y: 200),
      began: 1
    )
    fall.clip = .down
    func pose(_ now: Double) -> Pose {
      Pose(
        [fall],
        unit: 0,
        foot: foot,
        enemy: false,
        now: now,
        facing: facing,
        down: true
      )
    }
    let before = pose(fall.end - 0.001)
    let after = pose(fall.end + 0.001)
    XCTAssertNotEqual(
      before.heading, Pose.way(facing)
    )
    XCTAssertEqual(after.clip, .down)
    XCTAssertEqual(after.frame, before.frame)
    XCTAssertEqual(
      after.heading, before.heading
    )
  }

  func testPushAfterRecoil() throws {
    let fight = duel([
      Ability(
        "Ram",
        power: 100,
        kind: .crush,
        discipline: .unarmed,
        push: 100
      ),
    ])
    let old = fight.battle
    let id = try XCTUnwrap(old.next)
    let foe = 1 - id
    let action = Action(0, on: foe)
    fight.take(.use(action))
    var motion = fight.motion
    let beats = try XCTUnwrap(
      motion.tracks[foe]
    )
    XCTAssertEqual(beats.count, 2)
    let hit = try XCTUnwrap(beats.first)
    let slide = try XCTUnwrap(beats.last)
    XCTAssertEqual(hit.clip, .recoil)
    XCTAssertEqual(hit.end, slide.began)
    XCTAssertEqual(slide.from, hit.from)
    XCTAssertNotEqual(slide.from, slide.goal)
    XCTAssertEqual(
      slide.goal,
      fight.battle.units[foe].place
    )
    checkTransition(beats, hit, slide)
    XCTAssertEqual(motion.settles, slide.end)
    motion.perform(
      action, from: old, to: fight.battle
    )
    let next = try XCTUnwrap(
      motion.shots.last
    )
    XCTAssertGreaterThanOrEqual(
      next.began, slide.end
    )
  }

  private func checkTransition(
    _ beats: [Beat],
    _ hit: Beat,
    _ slide: Beat
  ) {
    func pose(_ time: Double) -> Pose {
      Pose(
        beats,
        unit: 1,
        foot: slide.goal,
        enemy: true,
        now: time
      )
    }
    let before = pose(hit.end - 0.001)
    let start = pose(slide.began)
    XCTAssertEqual(
      start.offset, before.offset
    )
    XCTAssertEqual(
      start.heading, before.heading
    )
    XCTAssertEqual(start.frame, before.frame)
    XCTAssertEqual(
      pose(slide.end).offset, .zero
    )
  }
}

extension GeraldTests {
  /// Match Metal before SpriteKit adds
  /// the battle sprite translation.
  private func centre(
    _ actor: Actor, _ model: Rig
  ) throws -> SIMD2<Float> {
    let mark = try XCTUnwrap(
      model.sigil(actor.frame, actor.clip)
        .first
    )
    let view = actor.seal[0]
    let yaw = actor.seal[1]
    let x = mark.x * yaw.x - mark.y * yaw.y
    let y = mark.x * yaw.y + mark.y * yaw.x
    let height = y / 2 + 0.8660254 * mark.z
    return SIMD2(
      view.x + x * view.z,
      view.y + height * view.w
    )
  }

  func testBattleReach() throws {
    let model = try knight()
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
        beat.pace = clip.speed * 2
        let time = Double(Rig.impact) + 0.5
        let pose = Pose(
          [beat],
          unit: 0,
          foot: start, enemy: false,
          now: time / Double(Rig.rate)
            / beat.pace
        )
        return pose.drive(model).x
          / sin(pose.heading)
      }
      let base = Double(
        model.drive(Rig.impact, clip)
      ) * 50 / 3.3
      let delta = abs(step(62) - base)
      XCTAssertLessThan(delta, 0.001)
      XCTAssertEqual(
        step(92), base + 30, accuracy: 0.001
      )
      XCTAssertEqual(
        step(120), base + 40, accuracy: 0.001
      )
    }
  }

  func testBattleSeal() throws {
    let model = try knight()
    var pose = Pose(
      [],
      unit: 0,
      foot: Point(x: 0, y: 0),
      enemy: false,
      now: 0
    )
    pose.clip = .hilt
    pose.extensionLength = 40
    func point(_ frame: Int) throws
      -> SIMD2<Float> {
      pose.frame = frame
      let actor = Actor(pose, model)
      let base = SIMD2<Float>(
        Float(actor.base.x),
        Float(actor.base.y)
      )
      let mark = try centre(actor, model)
      return base + mark * 80
    }
    let hit = try point(31)
    for frame in [46, 50, 54] {
      let held = try point(frame)
      XCTAssertEqual(
        hit.x, held.x, accuracy: 0.001
      )
      XCTAssertEqual(
        hit.y, held.y, accuracy: 0.001
      )
    }
  }

  func testPlaygroundSeal() throws {
    let model = try knight()
    var play = Playback()
    play.mode = 5
    play.reversed = true
    func point(_ frame: Int) throws
      -> SIMD2<Float> {
      let actor = Actor(
        1,
        play,
        model,
        tick: frame,
        size: CGSize(width: 390, height: 844)
      )
      return try centre(actor, model)
    }
    XCTAssertEqual(
      try point(31), try point(50)
    )
  }
}
