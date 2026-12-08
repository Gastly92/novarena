@testable import Novarena
import RuleSteward
import XCTest

/// The arena's scale and camera: spots to
/// screen points, and the camera kept over
/// the arena.
final class ArenaCameraTests: XCTestCase {
  /// The open arena, 1500 by 800 cm,
  /// turned a quarter turn, in a view 402
  /// by 400 points: 333 cm each way along
  /// its length (up the view), 335 across
  /// it.
  private let camera = ArenaCamera(
    .open,
    size: CGSize(width: 402, height: 400)
  )

  /// The camera stays over the arena, 50
  /// cm past its edges at most.
  func testClamp() {
    XCTAssertEqual(
      camera.clamp(Point(x: 0, y: 0)),
      Point(x: 283, y: 285)
    )
    XCTAssertEqual(
      camera.clamp(Point(x: 1500, y: 800)),
      Point(x: 1217, y: 515)
    )
    XCTAssertEqual(
      camera.clamp(Point(x: 700, y: 400)),
      Point(x: 700, y: 400)
    )
  }

  /// A view bigger than the arena shows
  /// its middle.
  func testClampBigView() {
    let big = ArenaCamera(
      .open,
      size: CGSize(width: 2000, height: 2000)
    )
    XCTAssertEqual(
      big.clamp(Point(x: 0, y: 0)),
      Point(x: 750, y: 400)
    )
  }

  /// The arena follows the finger, turned:
  /// a drag 60 points right and 30 up
  /// moves the centre 100 cm toward the
  /// arena's top and 50 cm toward its
  /// left.
  func testPanned() {
    XCTAssertEqual(
      camera.panned(
        Point(x: 750, y: 400),
        by: CGSize(width: 60, height: -30)
      ),
      Point(x: 700, y: 300)
    )
  }

  /// The spot under a point, turned: 60
  /// points right of the middle is 100 cm
  /// toward the arena's bottom, 30 up is
  /// 50 cm toward its right.
  func testSpot() {
    XCTAssertEqual(
      camera.spot(
        at: CGPoint(x: 261, y: 170),
        centre: Point(x: 750, y: 400)
      ),
      Point(x: 800, y: 500)
    )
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
  /// view's middle at 0.6 points a cm,
  /// turned: the arena's x up, its y
  /// right.
  func testLocation() {
    let size = CGSize(
      width: 400, height: 300
    )
    XCTAssertEqual(
      ArenaScale.location(
        x: 200,
        y: 150,
        centre: (100, 200),
        size: size
      ),
      CGPoint(x: 170, y: 90)
    )
  }

  /// What the arena tells UI tests of its
  /// clear area reads back; nothing else
  /// does.
  func testSays() throws {
    let said = ArenaScale.says(
      centre: (120, 340),
      area: CGRect(
        x: 0,
        y: 80.4,
        width: 390,
        height: 500
      )
    )
    XCTAssertEqual(
      said, "120 340 0 80 390 500"
    )
    let back = try XCTUnwrap(
      ArenaScale.probe(from: said)
    )
    XCTAssertEqual(back.centre.x, 120)
    XCTAssertEqual(back.centre.y, 340)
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
