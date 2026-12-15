@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

@MainActor
final class WalkingTouchTests: XCTestCase {
  private let middle = Point(x: 550, y: 200)
  private let camera = ArenaCamera(
    .open,
    size: CGSize(width: 400, height: 600)
  )

  /// Gerald walks 300 cm due east. Touch
  /// his body halfway there, then tap
  /// the empty circle at his destination.
  func testMidWalk() throws {
    let fight = Fight(stage: .moving)
    let end = Point(x: 700, y: 200)
    fight.place(end)
    fight.commit()
    let walk = try XCTUnwrap(
      fight.motion.tracks[0]
    )
    let first = try XCTUnwrap(walk.first)
    let last = try XCTUnwrap(walk.last)
    let half = (first.began + last.end) / 2
    fight.moving = true
    let body = CGPoint(x: 200, y: 270)
    let pressed = tap(body, fight, half)
    XCTAssertTrue(pressed.grabs)
    XCTAssertEqual(fight.inspected, 0)
    XCTAssertEqual(fight.actor?.place, end)
    fight.unpick()
    let empty = camera.location(
      of: end, centre: middle
    )
    let away = tap(empty, fight, half)
    XCTAssertFalse(away.grabs)
    XCTAssertNil(fight.inspected)
    XCTAssertEqual(fight.actor?.place, end)
    XCTAssertTrue(
      fight.motion.feet(at: last.end).isEmpty
    )
  }

  func testWaitingForTheCamera() throws {
    let fight = Fight(stage: .foes)
    let walk = try XCTUnwrap(
      fight.motion.tracks[2]?.first
    )
    let now = walk.began - 0.1
    XCTAssertEqual(
      fight.motion.feet(at: now)[2],
      walk.from
    )
    let start = camera.location(
      of: walk.from, centre: walk.from
    )
    let finger = tap(
      start, fight, now, centre: walk.from
    )
    XCTAssertFalse(finger.grabs)
    XCTAssertEqual(fight.inspected, 2)
  }

  private func tap(
    _ location: CGPoint,
    _ fight: Fight,
    _ now: Double,
    centre: Point? = nil
  ) -> ArenaTouch {
    let time = Date()
    let finger = ArenaTouch(
      at: location,
      time: time,
      camera: camera,
      fight: fight,
      visible: centre ?? middle,
      now: now
    )
    finger.lifted(
      at: location,
      by: .zero,
      time: time.addingTimeInterval(0.1),
      on: fight
    )
    return finger
  }
}
