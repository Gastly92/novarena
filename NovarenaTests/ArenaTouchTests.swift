@testable import Novarena
import RuleSteward
import XCTest

/// A finger on the arena: drags that pan
/// or move the ghost, taps, and long
/// presses.
@MainActor
final class ArenaTouchTests: XCTestCase {
  /// The open arena, in a view 402 by 400
  /// points.
  private let camera = ArenaCamera(
    .open,
    size: CGSize(width: 402, height: 400)
  )
  /// When each touch goes down.
  private let down = Date(
    timeIntervalSince1970: 0
  )

  /// Where spot `spot` is in the view,
  /// for `fight`.
  private func location(
    of spot: Point,
    in fight: Fight
  ) -> CGPoint {
    let centre = camera.clamp(fight.centre)
    return ArenaScale.location(
      x: spot.x,
      y: spot.y,
      centre: (centre.x, centre.y),
      middle: camera.middle,
      zoom: 1
    )
  }

  /// A drag off the unit on turn pans the
  /// arena with the finger (at a slant: 60
  /// points right and 30 up is 85 cm along
  /// the arena's length); under 10
  /// points, nothing moves.
  func testPans() {
    let fight = Fight()
    let start = CGPoint(x: 10, y: 10)
    var touch = ArenaTouch(
      at: start,
      time: down,
      camera: camera,
      fight: fight
    )
    XCTAssertFalse(touch.grabs)
    let before = fight.centre
    touch.moved(
      to: CGPoint(x: 14, y: 10),
      by: CGSize(width: 4, height: 0),
      on: fight
    )
    XCTAssertEqual(fight.centre, before)
    touch.moved(
      to: CGPoint(x: 70, y: -20),
      by: CGSize(width: 60, height: -30),
      on: fight
    )
    let from = touch.centre
    XCTAssertEqual(
      fight.centre,
      camera.clamp(Point(
        x: from.x - 85, y: from.y
      ))
    )
  }

  /// With Move on, a drag from the unit
  /// on turn moves its ghost.
  func testMovesTheGhost() throws {
    let fight = Fight(stage: .moving)
    let actor = try XCTUnwrap(fight.actor)
    let ghost = fight.ghost
    let start = location(
      of: actor.place, in: fight
    )
    var touch = ArenaTouch(
      at: start,
      time: down,
      camera: camera,
      fight: fight
    )
    XCTAssertTrue(touch.grabs)
    touch.moved(
      to: CGPoint(
        x: start.x + 60, y: start.y + 60
      ),
      by: CGSize(width: 60, height: 60),
      on: fight
    )
    XCTAssertNotEqual(fight.ghost, ghost)
  }

  /// A drag from where the unit on turn
  /// stands, above its circle, moves its
  /// ghost too, keeping the finger as far
  /// above it: lifted where it started,
  /// the ghost is back on the unit.
  func testGrabsWhereItStands() throws {
    let fight = Fight(stage: .moving)
    let actor = try XCTUnwrap(fight.actor)
    let foot = location(
      of: actor.place, in: fight
    )
    let start = CGPoint(
      x: foot.x, y: foot.y - 30
    )
    var touch = ArenaTouch(
      at: start,
      time: down,
      camera: camera,
      fight: fight
    )
    XCTAssertTrue(touch.grabs)
    XCTAssertEqual(
      touch.hold.dy, -30, accuracy: 0.001
    )
    touch.moved(
      to: CGPoint(
        x: start.x + 60, y: start.y
      ),
      by: CGSize(width: 60, height: 0),
      on: fight
    )
    XCTAssertNotEqual(
      fight.ghost, actor.place
    )
  }

  /// A tap where a unit stands picks that
  /// unit, though its circle isn't under
  /// the finger; held, it opens that
  /// unit's card. A drag from where
  /// another unit stands pans.
  func testPicksWhereItStands() {
    let fight = Fight()
    let ashka = fight.battle.units[2]
    let foot = location(
      of: ashka.place, in: fight
    )
    let above = CGPoint(
      x: foot.x, y: foot.y - 20
    )
    let tap = ArenaTouch(
      at: above,
      time: down,
      camera: camera,
      fight: fight
    )
    XCTAssertFalse(tap.grabs)
    tap.lifted(
      at: above,
      by: .zero,
      time: down,
      on: fight
    )
    XCTAssertEqual(fight.inspected, 2)
    XCTAssertFalse(fight.showsCard)
    let oswin = fight.battle.units[1]
    let held = location(
      of: oswin.place, in: fight
    )
    tap.lifted(
      at: CGPoint(
        x: held.x, y: held.y - 20
      ),
      by: .zero,
      time: down.addingTimeInterval(1),
      on: fight
    )
    XCTAssertEqual(fight.inspected, 1)
    XCTAssertTrue(fight.showsCard)
  }

  /// A tap where a knocked-out unit lies,
  /// or with no unit on turn, is a tap on
  /// the floor: once the battle's over,
  /// nothing's picked.
  func testTapsTheFallen() throws {
    let fight = Fight(stage: .end)
    let fallen = try XCTUnwrap(
      fight.battle.units.first {
        !$0.isUp
      }
    )
    fight.tap(
      unit: fallen.id, at: fallen.place
    )
    XCTAssertNil(fight.inspected)
  }

  /// A drag that comes back to where it
  /// started still ends as a drag: the
  /// ghost goes there, and nothing's
  /// picked as a tap would.
  func testOutAndBack() throws {
    let fight = Fight(stage: .moving)
    let actor = try XCTUnwrap(fight.actor)
    let start = location(
      of: actor.place, in: fight
    )
    var touch = ArenaTouch(
      at: start,
      time: down,
      camera: camera,
      fight: fight
    )
    touch.moved(
      to: CGPoint(
        x: start.x + 60, y: start.y
      ),
      by: CGSize(width: 60, height: 0),
      on: fight
    )
    let out = fight.ghost
    touch.moved(
      to: start, by: .zero, on: fight
    )
    XCTAssertTrue(touch.drags)
    XCTAssertNotEqual(fight.ghost, out)
    touch.lifted(
      at: start,
      by: .zero,
      time: down.addingTimeInterval(1),
      on: fight
    )
    XCTAssertNil(fight.inspected)
    XCTAssertFalse(fight.showsCard)
  }

  /// A tap picks the unit there; held
  /// half a second, it opens the unit's
  /// card. A drag lifted does neither.
  func testTapsAndHolds() {
    let fight = Fight()
    let ashka = fight.battle.units[2]
    let there = location(
      of: ashka.place, in: fight
    )
    let tap = ArenaTouch(
      at: there,
      time: down,
      camera: camera,
      fight: fight
    )
    tap.lifted(
      at: there,
      by: .zero,
      time: down.addingTimeInterval(0.4),
      on: fight
    )
    XCTAssertEqual(fight.inspected, 2)
    XCTAssertFalse(fight.showsCard)
    let oswin = fight.battle.units[1]
    let held = location(
      of: oswin.place, in: fight
    )
    tap.lifted(
      at: held,
      by: .zero,
      time: down.addingTimeInterval(0.5),
      on: fight
    )
    XCTAssertEqual(fight.inspected, 1)
    XCTAssertTrue(fight.showsCard)
    // Lifted after a drag (it pans),
    // nothing is picked.
    tap.lifted(
      at: there,
      by: CGSize(width: 60, height: 0),
      time: down,
      on: fight
    )
    XCTAssertEqual(fight.inspected, 1)
  }
}
