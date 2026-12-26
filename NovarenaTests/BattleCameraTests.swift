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
    try checkHandoff(.fast, hold: 0.1)
    try checkHandoff(.medium, hold: 0.2)
  }

  private func checkHandoff(
    _ speed: Settings.Speed, hold: Double
  ) throws {
    let fight = Fight(stage: .planned)
    fight.settings.speed = speed
    fight.target(2)
    fight.endTurn()
    let shots = fight.motion.shots
    let strike = try XCTUnwrap(
      shots.first {
        $0.beat?.clip == .swing
      }?.beat
    )
    let next = try XCTUnwrap(shots.last)
    XCTAssertNil(next.beat)
    XCTAssertGreaterThanOrEqual(
      next.began, strike.end + hold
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
        id == 0 ? .swing : .recoil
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

  /// A pick eases only as far as keeps
  /// its target in view: none for one
  /// already in view.
  func testGlideKeepsInView() {
    let near = Shot(
      spot: Point(x: 50, y: 50),
      began: 0,
      glides: true
    )
    XCTAssertEqual(
      near.aim(
        from: .zero, in: window, at: 0.4
      ),
      .zero
    )
    let far = Shot(
      spot: Point(x: 600, y: 600),
      began: 0,
      glides: true
    )
    let goal = Shot.project(600, 600)
    let rest = far.aim(
      from: .zero, in: window, at: 0.4
    )
    XCTAssertEqual(
      rest.x, goal.x - 140, accuracy: 0.001
    )
    XCTAssertEqual(
      rest.y, 0, accuracy: 0.001
    )
  }

  /// The commander's ally, picked, ends
  /// centred, even one already in view
  /// (0.0.54's notes).
  func testGlideCentres() {
    let near = Shot(
      spot: Point(x: 50, y: 50),
      began: 0,
      glides: true,
      centres: true
    )
    XCTAssertEqual(
      near.aim(
        from: .zero, in: window, at: 0.4
      ),
      Shot.project(50, 50)
    )
  }

  /// Picks in quick succession: each
  /// takes the last one's place, and the
  /// view goes on from where it got to.
  func testRapidPicks() throws {
    var motion = BattleMotion()
    motion.glide(to: Point(x: 600, y: 600))
    let first = try XCTUnwrap(
      motion.shots.last
    )
    var lens = BattleLens(origin: .zero)
    lens.prepare(
      motion, centre: .zero, manual: false
    )
    let half = first.began + 0.2
    let partway = lens.sample(
      window, at: half
    )
    XCTAssertGreaterThan(partway.x, 0)
    motion.glide(to: Point(x: 0, y: 900))
    XCTAssertEqual(motion.shots.count, 1)
    let second = try XCTUnwrap(
      motion.shots.last
    )
    XCTAssertTrue(second.glides)
    lens.prepare(
      motion, centre: .zero, manual: false
    )
    XCTAssertEqual(lens.origin, partway)
    let start = second.began
    XCTAssertEqual(
      lens.sample(window, at: start),
      partway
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
