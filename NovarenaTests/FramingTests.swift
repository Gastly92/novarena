@testable import ArenaArt
@testable import Novarena
import QuartzCore
import RuleSteward
import SpriteKit
import XCTest

/// The view framing a pair, wider if it
/// must, and the numbers over units
/// (0.0.80).
@MainActor
final class FramingTests: XCTestCase {
  private let window = BattleWindow(
    width: 400, above: 300, below: 300
  )

  /// Two feet close by are held at the
  /// player's zoom; far apart, the view
  /// widens until both have room; too
  /// far, it stops at three times.
  func testFrameHoldsBoth() {
    let one = Shot.project(Point(x: 0, y: 0))
    let near = Shot.project(
      Point(x: 100, y: 0)
    )
    let close = window.frame(one, near)
    XCTAssertEqual(close.wide, 1)
    XCTAssertEqual(
      close.centre.x, (one.x + near.x) / 2
    )
    let far = Shot.project(
      Point(x: 900, y: 0)
    )
    let held = window.frame(one, far)
    XCTAssertGreaterThan(held.wide, 1)
    XCTAssertLessThan(held.wide, 3)
    let room = window.scaled(by: held.wide)
    for foot in [one, far] {
      let rest = room.room(
        for: foot, from: held.centre
      )
      XCTAssertEqual(
        rest.x,
        held.centre.x,
        accuracy: 0.001
      )
      XCTAssertEqual(
        rest.y,
        held.centre.y,
        accuracy: 0.001
      )
    }
    let gone = Shot.project(
      Point(x: 9000, y: 0)
    )
    XCTAssertEqual(
      window.frame(one, gone).wide, 3
    )
  }

  /// A framing widens over its length,
  /// to hold both.
  func testWidth() {
    let far = Point(x: 900, y: 0)
    let framing = Shot(
      framing: Point(x: 0, y: 0),
      with: far,
      began: 0,
      pace: 1
    )
    let goal = window.frame(
      Shot.project(Point(x: 0, y: 0)),
      Shot.project(far)
    )
    XCTAssertEqual(
      framing.wide(
        from: 1, in: window, at: 0
      ),
      1
    )
    XCTAssertEqual(
      framing.wide(
        from: 1, in: window, at: framing.end
      ),
      goal.wide
    )
    XCTAssertEqual(
      framing.aim(
        from: .zero,
        in: window,
        at: framing.end
      ),
      goal.centre
    )
  }

  /// A swing holds the width; a walk and
  /// a pan ease back to the player's
  /// zoom.
  func testWidthAfter() {
    let far = Point(x: 900, y: 0)
    var leg = Beat(
      from: Point(x: 0, y: 0),
      goal: Point(x: 320, y: 0),
      began: 0
    )
    let walk = Shot(beat: leg, follows: true)
    XCTAssertEqual(
      walk.wide(
        from: 2, in: window, at: walk.end
      ),
      1
    )
    leg.clip = .swing
    let swing = Shot(
      beat: leg, follows: false
    )
    XCTAssertEqual(
      swing.wide(
        from: 2, in: window, at: swing.end
      ),
      2
    )
    let pan = Shot(spot: far, began: 0)
    XCTAssertEqual(
      pan.wide(
        from: 2, in: window, at: pan.end
      ),
      1
    )
  }

  /// The lens widens through a framing
  /// and comes back with the pan after;
  /// a framing dropped partway leaves the
  /// width where it got to, and a pan by
  /// hand puts it back.
  func testLensWidens() {
    let far = Point(x: 900, y: 0)
    let framing = Shot(
      framing: Point(x: 0, y: 0),
      with: far,
      began: 0,
      pace: 1
    )
    let back = Shot(
      spot: Point(x: 0, y: 0),
      began: framing.end
    )
    var motion = BattleMotion()
    motion.shots = [framing, back]
    var lens = BattleLens(origin: .zero)
    lens.prepare(
      motion, centre: .zero, manual: false
    )
    _ = lens.sample(window, at: framing.end)
    XCTAssertGreaterThan(lens.wide, 1)
    let width = lens.wide
    _ = lens.sample(window, at: back.end)
    XCTAssertEqual(lens.wide, 1)

    var cut = BattleLens(origin: .zero)
    cut.prepare(
      motion, centre: .zero, manual: false
    )
    _ = cut.sample(window, at: 0.2)
    let partway = cut.wide
    XCTAssertGreaterThan(partway, 1)
    XCTAssertLessThan(partway, width)
    motion.shots = [back]
    cut.prepare(
      motion, centre: .zero, manual: false
    )
    XCTAssertEqual(cut.widened, partway)
    cut.prepare(
      motion, centre: .zero, manual: true
    )
    XCTAssertEqual(cut.widened, 1)
  }

  /// The camera takes the player's zoom
  /// from the viewport.
  func testCameraScale() {
    let camera = SKCameraNode()
    BattlePlayer().direct(
      camera,
      motion: BattleMotion(),
      view: BattlePlayer.Viewport(
        centre: .zero,
        shift: 0,
        window: window,
        manual: false,
        scale: 0.5
      )
    )
    XCTAssertEqual(camera.xScale, 0.5)
  }

  /// The arena draws a number over the
  /// unit hit.
  func testArenaShowsPops() {
    let fight = Fight(stage: .striking)
    let scene = ArenaPaint.scene()
    ArenaPaint.paint(scene, ArenaPaint.Shown(
      drawing: fight.drawing,
      centre: fight.centre,
      shift: 0,
      zoom: 1,
      window: window,
      manual: false
    ))
    XCTAssertNotNil(scene.childNode(
      withName: "//" + Pop.name
    ))
  }
}
