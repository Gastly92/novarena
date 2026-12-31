@testable import ArenaArt
import MetalKit
@testable import Novarena
import RuleSteward
import SpriteKit
import XCTest

@MainActor
final class RosieTests: XCTestCase {
  func testSpiritPack() throws {
    let unit = RuleSteward.Unit.rosie
    let key = try XCTUnwrap(unit.contentID)
    let catalog = ArtCatalog.shared
    let pack = try XCTUnwrap(
      catalog.pack(key)
    )
    let image = try XCTUnwrap(
      ArtCatalog.portrait(key)?.cgImage
    )
    XCTAssertEqual(image.width, 576)
    XCTAssertEqual(image.height, 288)
    let clips = unit.abilities.map {
      catalog.clip(key, skill: $0.contentID)
    }
    XCTAssertEqual(
      clips, [.swing, .hilt, .thrust]
    )
    if let device =
      MTLCreateSystemDefaultDevice() {
      let painter = try Painter(device, pack)
      let skin = try XCTUnwrap(
        painter.spirit
      )
      XCTAssertEqual(skin.poses.count, 7)
    }
  }

  func testCastImpact() throws {
    let fight = Fight(stage: .foes)
    fight.advance()
    let tracks = fight.motion.tracks
    let cast = try XCTUnwrap(
      tracks[2]?.first { $0.clip == .hilt }
    )
    let hit = try XCTUnwrap(
      tracks[1]?.last
    )
    XCTAssertEqual(
      hit.began + 31 / 60.0 / hit.pace,
      cast.began + 61 / 60.0 / cast.pace,
      accuracy: 0.0001
    )
  }

  func testFireheartBeforeCast() throws {
    var battle = Battle(
      party: [.gerald, .oswin],
      foes: [.rosie, .kestrel]
    )
    battle.playPlainly()
    let fight = Fight(stage: .foes)
    fight.motion.fast = true
    let events = battle.log[...]
    fight.motion.regrow(events, in: battle)
    let start = try XCTUnwrap(
      fight.motion.hearts[2]
    )
    var skipped = fight.motion
    skipped.skipFocus()
    XCTAssertLessThanOrEqual(
      skipped.settles, start
    )
    fight.advance()
    let cast = try XCTUnwrap(
      fight.motion.tracks[2]?.first {
        $0.clip == .hilt
      }
    )
    XCTAssertGreaterThanOrEqual(
      cast.began, start + 1
    )
    let other = Battle(
      party: [.gerald, .oswin],
      foes: [.maren, .kestrel]
    )
    var motion = BattleMotion()
    motion.regrow(events, in: other)
    XCTAssertEqual(motion.settles, 0)
  }

  func testFireBob() throws {
    let fight = Fight(
      Battle(
        party: [.rosie],
        foes: [.oswin],
        places: [
          Point(x: 500, y: 400),
          Point(x: 700, y: 400),
        ]
      ),
      settings: .manual
    )
    fight.take(.use(Action(2, on: 1)))
    let tracks = fight.motion.tracks
    let cast = try XCTUnwrap(tracks[0]?.last)
    XCTAssertEqual(cast.clip, .thrust)
    XCTAssertEqual(
      tracks[1]?.last?.clip, .recoil
    )
    let time = cast.began + 61 / 60.0
    var pose = Pose(
      [cast],
      unit: 0,
      foot: cast.from,
      enemy: false,
      now: time
    )
    let flame = SpiritFX()
    flame.draw(
      &pose,
      beats: [cast],
      heart: nil,
      now: time
    )
    XCTAssertFalse(
      flame.root.children.isEmpty
    )
  }
}
