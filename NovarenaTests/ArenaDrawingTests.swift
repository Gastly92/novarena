@testable import Novarena
import RuleSteward
import XCTest

/// What the arena shows, decided before
/// the scene draws it.
final class ArenaDrawingTests: XCTestCase {
  /// A unit up standing in front of
  /// another up, overlapping it, is drawn
  /// see-through; the one behind, one far
  /// off and one knocked out aren't.
  func testCovers() {
    let back = token(1, 500, 500)
    let front = token(2, 500, 520)
    let far = token(3, 1400, 500)
    let down = token(
      4, 500, 540, isUp: false
    )
    let drawing = drawing(
      [back, front, far, down]
    )
    XCTAssertTrue(drawing.covers(front))
    XCTAssertFalse(drawing.covers(back))
    XCTAssertFalse(drawing.covers(far))
    XCTAssertFalse(drawing.covers(down))
  }

  /// The open arena with `tokens` alone.
  private func drawing(
    _ tokens: [ArenaDrawing.Token]
  ) -> ArenaDrawing {
    ArenaDrawing(
      width: 1500,
      height: 800,
      patches: [],
      zones: [],
      walls: [],
      range: [],
      cell: 50,
      tokens: tokens,
      ghost: nil,
      reach: nil
    )
  }

  /// Small party unit `id` at `x`, `y`.
  private func token(
    _ id: Int,
    _ x: Int,
    _ y: Int,
    isUp: Bool = true
  ) -> ArenaDrawing.Token {
    ArenaDrawing.Token(
      id: id,
      place: Point(x: x, y: y),
      radius: 25,
      initial: "A",
      side: .party,
      isUp: isUp,
      mark: nil,
      facing: Point(x: 0, y: 1)
    )
  }
}
