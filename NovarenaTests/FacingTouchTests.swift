@testable import Novarena
import RuleSteward
import XCTest

/// A tap on the arena while Wait chooses
/// which way to face (D4).
@MainActor
final class FacingTouchTests: XCTestCase {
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

  /// While Wait chooses which way to
  /// face, a tap over the unit's own
  /// figure, just in front of it up the
  /// screen, is the floor there, not its
  /// own spot (0.0.55's notes): it turns
  /// that way.
  func testFacesOverItsFigure() throws {
    let fight = Fight(stage: .facing)
    let actor = try XCTUnwrap(fight.actor)
    let foot = location(
      of: actor.place, in: fight
    )
    let above = CGPoint(
      x: foot.x, y: foot.y - 30
    )
    let tap = ArenaTouch(
      at: above,
      time: down,
      camera: camera,
      fight: fight
    )
    tap.lifted(
      at: above,
      by: .zero,
      time: down,
      on: fight
    )
    let spot = camera.floor(
      at: above, centre: tap.centre
    )
    XCTAssertEqual(fight.faced, spot)
    XCTAssertNotEqual(spot, actor.place)
    let way = fight.heading(of: actor)
    let toward = Point(
      x: spot.x - actor.place.x,
      y: spot.y - actor.place.y
    )
    // The same way: no turn between them,
    // and not opposite.
    XCTAssertEqual(
      way.x * toward.y, way.y * toward.x
    )
    XCTAssertGreaterThan(
      way.x * toward.x + way.y * toward.y,
      0
    )
  }
}
