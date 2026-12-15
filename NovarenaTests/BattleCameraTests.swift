@testable import ArenaArt
@testable import Novarena
import RuleSteward
import SpriteKit
import XCTest

@MainActor
final class BattleCameraTests: XCTestCase {
  private let window = BattleWindow(
    width: 400, above: 300, below: 300
  )

  func testWalkAndFollow() {
    let leg = Beat(
      from: Point(x: 0, y: 0),
      goal: Point(x: 320, y: 0),
      began: 0
    )
    let ally = Shot(
      beat: leg, follows: false
    )
    let foe = Shot(beat: leg, follows: true)
    XCTAssertEqual(
      ally.aim(
        from: .zero, in: window, at: 0.5
      ),
      .zero
    )
    XCTAssertEqual(
      foe.aim(
        from: .zero, in: window, at: 0.5
      ),
      Shot.project(160, 0)
    )
    let edge = ally.aim(
      from: .zero, in: window, at: 1
    )
    XCTAssertEqual(
      edge.x,
      Shot.project(320, 0).x - 140,
      accuracy: 0.001
    )
  }

  func testFullSwingBeforeHandoff() throws {
    let fight = Fight(stage: .planned)
    fight.target(2)
    fight.endTurn()
    let shots = fight.motion.shots
    let strike = try XCTUnwrap(
      shots.first {
        $0.beat?.clip == .holyBlade
      }?.beat
    )
    let next = try XCTUnwrap(shots.last)
    XCTAssertNil(next.beat)
    XCTAssertGreaterThanOrEqual(
      next.began, strike.end + 0.2
    )
    for id in [0, 2] {
      let beats = try XCTUnwrap(
        fight.motion.tracks[id]
      )
      let pose = Pose(
        beats,
        unit: id,
        foot: fight.battle.units[id].place,
        enemy: id == 2,
        now: strike.began + 131.5 / 60
      )
      XCTAssertEqual(pose.frame, 131)
      XCTAssertEqual(
        pose.clip,
        id == 0 ? .holyBlade : .recoil
      )
    }
  }

  func testRepaintAndManualPan() throws {
    var motion = BattleMotion()
    motion.focus(Point(x: 400, y: 0))
    let pan = try XCTUnwrap(
      motion.shots.first
    )
    var lens = BattleLens(origin: .zero)
    lens.prepare(
      motion, centre: .zero, manual: false
    )
    let half = pan.began + 0.2
    let spot = lens.sample(window, at: half)
    XCTAssertEqual(
      spot.x,
      Shot.project(200, 0).x,
      accuracy: 0.001
    )
    lens.prepare(
      motion, centre: spot, manual: false
    )
    XCTAssertEqual(
      lens.sample(window, at: half), spot
    )
    lens.prepare(
      motion, centre: spot, manual: true
    )
    XCTAssertEqual(
      lens.sample(window, at: pan.end), spot
    )
  }

  func testPanelChange() {
    let lift = PanelShift(
      from: 40, goal: 100, began: 1
    )
    XCTAssertEqual(lift.value(1), 40)
    XCTAssertTrue(lift.moves(1.125))
    XCTAssertEqual(lift.value(1.125), 70)
    XCTAssertFalse(lift.moves(1.25))
    XCTAssertEqual(lift.value(1.25), 100)
  }

  func testSkipKeepsThePartySwing() throws {
    let fight = Fight(stage: .planned)
    fight.target(2)
    fight.endTurn()
    let before = try XCTUnwrap(
      fight.motion.tracks[0]?.last
    )
    fight.skip()
    XCTAssertEqual(
      fight.motion.tracks[0]?.last, before
    )
    XCTAssertEqual(
      fight.motion.shots.last?.target,
      fight.centre
    )
  }

  func testTouchDuringPan() {
    let fight = Fight()
    let player = BattlePlayer()
    let spot = Point(x: 400, y: 200)
    player.direct(
      SKCameraNode(),
      motion: fight.motion,
      view: BattlePlayer.Viewport(
        centre: ArenaPaint.placed(spot),
        shift: 40,
        window: window,
        manual: false
      )
    )
    let finger = ArenaTouch(
      at: .zero,
      time: Date(),
      camera: ArenaCamera(
        fight.battle.arena,
        size: CGSize(width: 400, height: 600)
      ),
      fight: fight,
      visible: player.visible
    )
    XCTAssertEqual(finger.centre, spot)
  }
}
