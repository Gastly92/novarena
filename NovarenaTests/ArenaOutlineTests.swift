@testable import Novarena
import RuleSteward
import XCTest

/// The move area's outline (D2).
@MainActor
final class ArenaOutlineTests: XCTestCase {
  /// One spot: a loop round its cell,
  /// its four corners, clockwise from the
  /// top left. None for no spots.
  func testOneCell() {
    let loops = ArenaOutline.loops(
      [Point(x: 40, y: 60)],
      cell: 20,
      rounds: 0
    )
    let square = [
      CGPoint(x: 30, y: 50),
      CGPoint(x: 50, y: 50),
      CGPoint(x: 50, y: 70),
      CGPoint(x: 30, y: 70),
    ]
    XCTAssertEqual(loops, [square])
    XCTAssertTrue(
      ArenaOutline.loops([], cell: 20)
        .isEmpty
    )
  }

  /// A ring of eight cells round a gap:
  /// a loop round it, only its corners
  /// (the cells' sides along a straight
  /// edge joined), and one round the gap.
  func testHole() {
    let spots = (0..<9)
      .filter { $0 != 4 }
      .map {
        Point(x: $0 % 3 * 20, y: $0 / 3 * 20)
      }
    let loops = ArenaOutline.loops(
      spots, cell: 20, rounds: 0
    )
    XCTAssertEqual(loops, [
      [
        CGPoint(x: -10, y: -10),
        CGPoint(x: 50, y: -10),
        CGPoint(x: 50, y: 50),
        CGPoint(x: -10, y: 50),
      ],
      [
        CGPoint(x: 10, y: 10),
        CGPoint(x: 10, y: 30),
        CGPoint(x: 30, y: 30),
        CGPoint(x: 30, y: 10),
      ],
    ])
  }

  /// Two holes touching corner to corner,
  /// either way round: a loop round each,
  /// never one round both, which cutting
  /// its corners would bridge.
  func testHolesTouching() {
    let loops = [
      [Point(x: 2, y: 1), Point(x: 1, y: 2)],
      [Point(x: 1, y: 1), Point(x: 2, y: 2)],
    ]
    .map(grid)
    let outer = [
      CGPoint(x: -10, y: -10),
      CGPoint(x: 70, y: -10),
      CGPoint(x: 70, y: 70),
      CGPoint(x: -10, y: 70),
    ]
    XCTAssertEqual(loops[0], [
      outer,
      [
        CGPoint(x: 30, y: 30),
        CGPoint(x: 10, y: 30),
        CGPoint(x: 10, y: 50),
        CGPoint(x: 30, y: 50),
      ],
      [
        CGPoint(x: 30, y: 10),
        CGPoint(x: 30, y: 30),
        CGPoint(x: 50, y: 30),
        CGPoint(x: 50, y: 10),
      ],
    ])
    XCTAssertEqual(loops[1], [
      outer,
      [
        CGPoint(x: 10, y: 10),
        CGPoint(x: 10, y: 30),
        CGPoint(x: 30, y: 30),
        CGPoint(x: 30, y: 10),
      ],
      [
        CGPoint(x: 30, y: 30),
        CGPoint(x: 30, y: 50),
        CGPoint(x: 50, y: 50),
        CGPoint(x: 50, y: 30),
      ],
    ])
  }

  /// The loops round a grid of four by
  /// four cells but `holes`, uncut.
  private func grid(
    but holes: [Point]
  ) -> [[CGPoint]] {
    let spots = (0..<16)
      .map { Point(x: $0 % 4, y: $0 / 4) }
      .filter { !holes.contains($0) }
      .map {
        Point(x: $0.x * 20, y: $0.y * 20)
      }
    return ArenaOutline.loops(
      spots, cell: 20, rounds: 0
    )
  }

  /// Cutting a square's corners once:
  /// eight points, each side keeping its
  /// middle half. Too few points to cut,
  /// or no rounds, leave it.
  func testSmooths() {
    let square = [
      CGPoint.zero,
      CGPoint(x: 40, y: 0),
      CGPoint(x: 40, y: 40),
      CGPoint(x: 0, y: 40),
    ]
    let cut = ArenaOutline.smoothed(
      square, rounds: 1
    )
    XCTAssertEqual(cut.count, 8)
    XCTAssertEqual(
      cut.prefix(2),
      [
        CGPoint(x: 10, y: 0),
        CGPoint(x: 30, y: 0),
      ]
    )
    let line = Array(square.prefix(2))
    XCTAssertEqual(
      ArenaOutline.smoothed(line, rounds: 2),
      line
    )
  }

  /// A move planned: the arena draws its
  /// area as one outline, cut smooth.
  func testDrawsTheArea() {
    let drawing = Fight(stage: .moving)
      .drawing
    let loops = drawing.outline
    XCTAssertFalse(loops.isEmpty)
    XCTAssertGreaterThan(
      loops[0].count, 8
    )
    XCTAssertTrue(
      Fight().drawing.outline.isEmpty
    )
  }
}
