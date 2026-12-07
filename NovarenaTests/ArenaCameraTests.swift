@testable import Novarena
import RuleSteward
import XCTest

/// The arena's scale and camera: spots to
/// screen points, and the camera kept over
/// the arena.
final class ArenaCameraTests: XCTestCase {
  /// The open arena, 1500 by 800 cm, in a
  /// view 402 by 400 points: 335 by 333 cm
  /// each way from the middle.
  private let camera = ArenaCamera(
    .open,
    size: CGSize(width: 402, height: 400)
  )

  /// The camera stays over the arena, 50
  /// cm past its edges at most.
  func testClamp() {
    XCTAssertEqual(
      camera.clamp(Point(x: 0, y: 0)),
      Point(x: 285, y: 283)
    )
    XCTAssertEqual(
      camera.clamp(Point(x: 1500, y: 800)),
      Point(x: 1215, y: 517)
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

  /// The arena follows the finger: a drag
  /// 60 points right and 30 up moves the
  /// centre 100 cm left and 50 cm down.
  func testPanned() {
    XCTAssertEqual(
      camera.panned(
        Point(x: 750, y: 400),
        by: CGSize(width: 60, height: -30)
      ),
      Point(x: 650, y: 450)
    )
  }

  /// The spot under a point: 60 points
  /// right of the middle and 30 up is
  /// 100 cm right and 50 cm up.
  func testSpot() {
    XCTAssertEqual(
      camera.spot(
        at: CGPoint(x: 261, y: 170),
        centre: Point(x: 750, y: 400)
      ),
      Point(x: 850, y: 350)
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
  /// view's middle at 0.6 points a cm.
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
      CGPoint(x: 260, y: 120)
    )
  }

  /// What the arena tells UI tests of its
  /// centre reads back; nothing else does.
  func testSays() throws {
    let said = ArenaScale.says(
      centre: (120, 340)
    )
    XCTAssertEqual(said, "120 340")
    let back = try XCTUnwrap(
      ArenaScale.centre(from: said)
    )
    XCTAssertEqual(back.x, 120)
    XCTAssertEqual(back.y, 340)
    XCTAssertNil(ArenaScale.centre(from: ""))
  }
}
