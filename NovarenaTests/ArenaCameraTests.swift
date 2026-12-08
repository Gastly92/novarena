@testable import Novarena
import RuleSteward
import XCTest

/// The arena's scale and camera: spots to
/// screen points and back, seen at a
/// slant, and the camera kept on the
/// arena.
final class ArenaCameraTests: XCTestCase {
  /// The open arena, 1500 by 800 cm, in a
  /// view 402 by 400 points, at zoom 1.
  private let camera = ArenaCamera(
    .open,
    size: CGSize(width: 402, height: 400)
  )

  /// The camera's middle stays on the
  /// arena, 50 cm past its edges at most.
  func testClamp() {
    XCTAssertEqual(
      camera.clamp(Point(x: 0, y: 0)),
      Point(x: 0, y: 0)
    )
    XCTAssertEqual(
      camera.clamp(Point(x: -100, y: 900)),
      Point(x: -50, y: 850)
    )
    XCTAssertEqual(
      camera.clamp(Point(x: 1600, y: -60)),
      Point(x: 1550, y: -50)
    )
  }

  /// The arena follows the finger, at a
  /// slant: a drag 60 points right and 30
  /// up moves the centre 85 cm back
  /// along the arena's length.
  func testPanned() {
    XCTAssertEqual(
      camera.panned(
        Point(x: 750, y: 400),
        by: CGSize(width: 60, height: -30)
      ),
      Point(x: 665, y: 400)
    )
  }

  /// The floor under a point: 60 points
  /// right of the middle and 30 up is 85
  /// cm along the arena's length.
  func testFloor() {
    XCTAssertEqual(
      camera.floor(
        at: CGPoint(x: 261, y: 170),
        centre: Point(x: 750, y: 400)
      ),
      Point(x: 835, y: 400)
    )
  }

  /// With the centre drawn lower down,
  /// the floor under a point moves with
  /// it.
  func testDown() {
    let low = ArenaCamera(
      .open,
      size: CGSize(width: 402, height: 400),
      down: 260
    )
    XCTAssertEqual(
      low.middle, CGPoint(x: 201, y: 260)
    )
    XCTAssertEqual(
      low.floor(
        at: CGPoint(x: 261, y: 230),
        centre: Point(x: 750, y: 400)
      ),
      Point(x: 835, y: 400)
    )
  }

  /// The centre is drawn in the clear
  /// area's middle, and kept there; while
  /// the arena holds, it stays where it
  /// was kept, or follows the middle if
  /// none was.
  func testAnchor() {
    let live = ArenaCamera.Anchor(
      live: 300, holds: false
    )
    XCTAssertEqual(live.middle(250), 300)
    XCTAssertEqual(live.keep(250), 300)
    let held = ArenaCamera.Anchor(
      live: 400, holds: true
    )
    XCTAssertEqual(held.middle(300), 300)
    XCTAssertEqual(held.keep(300), 300)
    XCTAssertEqual(held.middle(nil), 400)
    XCTAssertNil(held.keep(nil))
  }

  /// Under 10 points is a tap.
  func testIsTap() {
    XCTAssertTrue(
      ArenaCamera.isTap(
        CGSize(width: 6, height: 7)
      )
    )
    XCTAssertFalse(
      ArenaCamera.isTap(
        CGSize(width: 6, height: 8)
      )
    )
  }

  /// A spot's screen point, from the
  /// view's middle at a point a cm: along
  /// the arena's length is up and right,
  /// across it down and right, half as
  /// far down as across.
  func testLocation() {
    let point = ArenaScale.location(
      x: 200,
      y: 150,
      centre: (100, 200),
      middle: CGPoint(x: 200, y: 150),
      zoom: 1
    )
    XCTAssertEqual(
      point.x, 235.355, accuracy: 0.001
    )
    XCTAssertEqual(
      point.y, 96.967, accuracy: 0.001
    )
  }

  /// A step across the floor goes back
  /// from the screen to where it was, at
  /// any zoom.
  func testStepBack() {
    let screen = ArenaScale.offset(
      x: 120, y: -45, zoom: 1.7
    )
    let back = ArenaScale.step(
      screen, zoom: 1.7
    )
    XCTAssertEqual(
      back.x, 120, accuracy: 0.001
    )
    XCTAssertEqual(
      back.y, -45, accuracy: 0.001
    )
  }

  /// A pinch zooms from where it began,
  /// between 0.4 and 2.5.
  func testZoomed() {
    XCTAssertEqual(
      ArenaCamera.zoomed(1, by: 2), 2
    )
    XCTAssertEqual(
      ArenaCamera.zoomed(2, by: 2), 2.5
    )
    XCTAssertEqual(
      ArenaCamera.zoomed(1, by: 0.1), 0.4
    )
  }

  /// A small unit stands 35 points wide
  /// and 60 tall at zoom 1, twice that at
  /// zoom 2, up from its circle's middle.
  func testBody() {
    XCTAssertEqual(
      ArenaCamera.body(radius: 25),
      CGSize(width: 35, height: 60)
    )
    let near = ArenaCamera(
      .open,
      size: CGSize(width: 402, height: 400),
      zoom: 2
    )
    XCTAssertEqual(
      near.body(
        of: token(0, 750, 400),
        centre: Point(x: 750, y: 400)
      ),
      CGRect(
        x: 166, y: 80, width: 70, height: 120
      )
    )
  }

  /// A touch where a unit stands is on
  /// that unit (the front one, where two
  /// overlap); elsewhere, on the floor,
  /// below a unit's middle too.
  func testHit() {
    let front = token(0, 750, 400)
    let back = token(1, 800, 350)
    let tokens = [back, front]
    let centre = Point(x: 750, y: 400)
    let hits = [
      (201.0, 205.0), (201, 170), (201, 150),
      (201, 120), (261, 170),
    ]
    .map {
      camera.hit(
        at: CGPoint(x: $0.0, y: $0.1),
        centre: centre,
        among: tokens
      )
    }
    XCTAssertEqual(hits, [
      .floor(Point(x: 743, y: 407)),
      .unit(0, place: front.place),
      .unit(0, place: front.place),
      .unit(1, place: back.place),
      .floor(Point(x: 835, y: 400)),
    ])
    XCTAssertEqual(
      hits.map(\.spot)[1], front.place
    )
  }

  /// Small party unit `id` at `x`, `y`.
  private func token(
    _ id: Int,
    _ x: Int,
    _ y: Int
  ) -> ArenaDrawing.Token {
    ArenaDrawing.Token(
      id: id,
      place: Point(x: x, y: y),
      radius: 25,
      initial: "A",
      side: .party,
      isUp: true,
      mark: nil
    )
  }

  /// What the arena tells UI tests of its
  /// clear area and zoom reads back;
  /// nothing else does.
  func testSays() throws {
    let said = ArenaScale.says(
      centre: (120, 340),
      area: CGRect(
        x: 0,
        y: 80.4,
        width: 390,
        height: 500
      ),
      zoom: 1.25,
      down: 200.4
    )
    XCTAssertEqual(
      said, "120 340 0 80 390 500 125 200"
    )
    let back = try XCTUnwrap(
      ArenaScale.probe(from: said)
    )
    XCTAssertEqual(back.centre.x, 120)
    XCTAssertEqual(back.centre.y, 340)
    XCTAssertEqual(back.zoom, 1.25)
    XCTAssertEqual(
      back.middle, CGPoint(x: 195, y: 200)
    )
    XCTAssertEqual(
      back.area,
      CGRect(
        x: 0, y: 80, width: 390, height: 500
      )
    )
    XCTAssertNil(ArenaScale.probe(from: ""))
  }

  /// The clear area: what's left between
  /// the panels (none taken where they're
  /// off the view), never less than a
  /// point high; a point in it, from its
  /// corner.
  func testArea() {
    let size = CGSize(
      width: 390, height: 700
    )
    let area = ArenaCamera.area(
      of: size, top: 80, bottom: 220
    )
    XCTAssertEqual(
      area,
      CGRect(
        x: 0, y: 80, width: 390, height: 400
      )
    )
    XCTAssertEqual(
      ArenaCamera.area(
        of: size, top: 400, bottom: 400
      ).height,
      1
    )
    XCTAssertEqual(
      ArenaCamera.area(
        of: size, top: -20, bottom: -5000
      ),
      CGRect(
        x: 0, y: 0, width: 390, height: 700
      )
    )
    XCTAssertEqual(
      ArenaCamera.local(
        area, CGPoint(x: 10, y: 100)
      ),
      CGPoint(x: 10, y: 20)
    )
  }
}
