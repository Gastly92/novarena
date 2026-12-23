@testable import ArenaArt
import QuartzCore
import SpriteKit
import XCTest

/// The numbers over units (0.0.80).
@MainActor
final class PopTests: XCTestCase {
  /// A number starts big and solid,
  /// rises, fades and goes; damage is
  /// plain, a mend has a plus.
  func testPopLook() throws {
    let pop = Pop(
      unit: 0,
      amount: -1004,
      began: 10,
      pace: 1
    )
    XCTAssertEqual(pop.text, "1,004")
    XCTAssertNil(pop.look(at: 9.9))
    XCTAssertNil(pop.look(at: pop.end))
    let first = try XCTUnwrap(
      pop.look(at: 10)
    )
    XCTAssertEqual(first.alpha, 1)
    XCTAssertEqual(first.rise, 0)
    XCTAssertEqual(first.size, 1.4)
    let late = try XCTUnwrap(
      pop.look(at: 10.8)
    )
    XCTAssertLessThan(late.alpha, 1)
    XCTAssertGreaterThan(late.rise, 20)
    XCTAssertEqual(late.size, 1)
    let mend = Pop(
      unit: 0,
      amount: 700,
      began: 0,
      pace: 1
    )
    XCTAssertEqual(mend.text, "+700")
  }

  /// A second number over the same unit
  /// follows the first by a moment;
  /// another unit's doesn't wait.
  func testPopsTakeTurns() {
    var motion = BattleMotion()
    motion.pop(-5, over: 1)
    motion.pop(-7, over: 1)
    motion.pop(3, over: 2)
    let pops = motion.pops
    XCTAssertEqual(pops.count, 3)
    XCTAssertEqual(
      pops[1].began,
      pops[0].began + 0.3,
      accuracy: 0.001
    )
    XCTAssertLessThan(
      pops[2].began, pops[1].began
    )
  }

  /// A number's label shows while it
  /// plays and hides once it's over.
  func testPopLabel() throws {
    let now = CACurrentMediaTime()
    let spot = CGPoint(x: 5, y: 9)
    let live = Pop(
      unit: 0,
      amount: -5,
      began: now,
      pace: 1
    )
    let label = try XCTUnwrap(
      live.node(at: spot) as? SKLabelNode
    )
    XCTAssertEqual(label.name, Pop.name)
    XCTAssertGreaterThan(label.alpha, 0)
    XCTAssertEqual(label.position.x, 5)
    XCTAssertGreaterThanOrEqual(
      label.position.y, 9
    )
    let over = Pop(
      unit: 0,
      amount: 5,
      began: now - 10,
      pace: 1
    )
    XCTAssertEqual(
      over.node(at: spot).alpha, 0
    )
    Rise(
      pop: live, label: nil, from: spot
    )
    .draw()
  }
}
