@testable import ArenaArt
@testable import Novarena
import QuartzCore
import RuleSteward
import SpriteKit
import XCTest

/// When numbers show, and touches while
/// the view is wide (Dot's review of
/// 0.0.80).
@MainActor
final class FightNumbersTests: XCTestCase {
  /// Oswin, burning from Ashka's comet,
  /// ends his turn by hand: what the
  /// burn costs shows over him.
  func testTurnEndBurn() {
    let fight = Fight(stage: .foes)
    fight.skip()
    XCTAssertEqual(fight.actor?.id, 1)
    XCTAssertTrue(fight.motion.pops.isEmpty)
    fight.endTurn()
    XCTAssertTrue(
      fight.motion.pops.contains {
        $0.unit == 1 && $0.amount < 0
      },
      "\(fight.latest)"
    )
  }

  /// Maren walks, then heals Gerald: the
  /// number waits for her walk to end.
  func testMendWaitsForWalk() throws {
    let fight = Fight(stage: .healing)
    let maren = try XCTUnwrap(fight.actor)
    let moves = [
      (0, -40), (0, 40), (-40, 0), (40, 0),
    ]
    for move in moves {
      fight.place(Point(
        x: maren.place.x + move.0,
        y: maren.place.y + move.1
      ))
      fight.target(0)
      if fight.ghost != nil, fight.canUse {
        break
      }
    }
    XCTAssertNotNil(fight.ghost)
    fight.use()
    let walk = try XCTUnwrap(
      fight.motion.tracks[maren.id]?.last {
        $0.clip == .trot
      }
    )
    let pop = try XCTUnwrap(
      fight.motion.pops.first
    )
    XCTAssertGreaterThan(pop.amount, 0)
    XCTAssertGreaterThanOrEqual(
      pop.began, walk.end
    )
  }

  /// The commander's Restore on Oswin:
  /// what it mends shows over him.
  func testRestoreShows() {
    let fight = Fight(stage: .ordering)
    fight.command(.restore(1))
    XCTAssertTrue(
      fight.motion.pops.contains {
        $0.unit == 1 && $0.amount > 0
      }
    )
  }

  /// A camera seen twice as wide draws a
  /// unit half as far from the middle,
  /// and a touch there lands on its
  /// spot; at the player's zoom the same
  /// point is somewhere else.
  func testTouchWhileWide() {
    let fight = Fight()
    let base = ArenaCamera(
      fight.battle.arena,
      size: CGSize(width: 402, height: 600)
    )
    let wide = ArenaCamera(base, wide: 2)
    XCTAssertEqual(wide.zoom, 0.5)
    XCTAssertEqual(wide.middle, base.middle)
    let centre = fight.centre
    let foe = fight.battle.units[2]
    let tokens = fight.drawing.tokens
    let near = wide.location(
      of: foe.place, centre: centre
    )
    let far = base.location(
      of: foe.place, centre: centre
    )
    XCTAssertEqual(
      near.x - base.middle.x,
      (far.x - base.middle.x) / 2,
      accuracy: 0.001
    )
    XCTAssertEqual(
      wide.hit(
        at: near,
        centre: centre,
        among: tokens
      )
      .spot,
      foe.place
    )
    XCTAssertNotEqual(
      base.hit(
        at: near,
        centre: centre,
        among: tokens
      )
      .spot,
      foe.place
    )
  }

  /// The player reports the width it
  /// draws: wide while a swing holds a
  /// framing's width, back to 1 with
  /// nothing queued.
  func testPlayerWidth() {
    let now = CACurrentMediaTime()
    let framing = Shot(
      framing: Point(x: 0, y: 0),
      with: Point(x: 900, y: 0),
      began: now - 1,
      pace: 1
    )
    var swing = Beat(
      from: Point(x: 0, y: 0),
      goal: Point(x: 900, y: 0),
      began: framing.end
    )
    swing.clip = .swing
    var motion = BattleMotion()
    motion.shots = [
      framing,
      Shot(beat: swing, follows: false),
    ]
    let player = BattlePlayer()
    let camera = SKCameraNode()
    func direct(_ motion: BattleMotion) {
      player.direct(
        camera,
        motion: motion,
        view: BattlePlayer.Viewport(
          centre: .zero,
          shift: 0,
          window: BattleWindow(
            width: 400,
            above: 300,
            below: 300
          ),
          manual: false
        )
      )
    }
    direct(motion)
    XCTAssertGreaterThan(player.wide, 1)
    // The node keeps its scale less
    // exactly than a Double.
    XCTAssertEqual(
      camera.xScale,
      player.wide,
      accuracy: 0.001
    )
    direct(BattleMotion())
    XCTAssertEqual(player.wide, 1)
    XCTAssertEqual(camera.xScale, 1)
  }
}
