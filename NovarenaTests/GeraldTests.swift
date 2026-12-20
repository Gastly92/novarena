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
      contentID: base.contentID,
      kind: base.kind,
      stats: base.stats,
      layers: base.layers,
      abilities: skills,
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

  func testReorderedSkills() throws {
    let skills = RuleSteward.Unit.gerald
      .abilities
    let clips: [Gerald.Clip] = [
      .hilt, .thrust, .holyBlade,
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
        contentID: "gerald.future",
        power: 50_000,
        kind: .slash,
        discipline: .blades,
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
      held.frame, Gerald.frames - 1
    )
  }

  func testPlayground() throws {
    let model = try Gerald()
    var play = Playback()
    play.mode = 4
    XCTAssertEqual(play.clip(0), .thrust)
    play.mode = 5
    play.reversed = true
    XCTAssertEqual(play.clip(1), .hilt)
    play.mode = 6
    XCTAssertEqual(play.clip(0), .down)
    for clip in [Gerald.Clip.thrust, .hilt] {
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
