@testable import Novarena
import RuleSteward
import XCTest

/// The fen's ground on screen: what the
/// battle info explains, and the fight at
/// Home fought there.
@MainActor
final class GroundTests: XCTestCase {
  /// One of each kind, in order: the bog,
  /// then the vents (two patches, one
  /// name).
  func testKinds() {
    XCTAssertEqual(
      Ground.kinds(in: .fen).map(\.name),
      ["Bog", "Vents"]
    )
    XCTAssertTrue(
      Ground.kinds(in: .open).isEmpty
    )
  }

  /// What each kind does.
  func testSays() {
    XCTAssertEqual(
      Footing.rough(200).says,
      """
      Slow going: crossing it takes 200% \
      of the usual movement
      """
    )
    XCTAssertEqual(
      Footing.burning(40).says,
      """
      Burns whoever ends a turn on it: 40 \
      fire damage, before layers
      """
    )
  }

  /// Home's fight is in the fen; the fen
  /// stage's plan stops short in the bog.
  func testFen() {
    XCTAssertEqual(
      Lineup().fight().battle.arena
        .grounds.count,
      3
    )
    let fight = Fight(stage: .fen)
    XCTAssertNotNil(fight.ghost)
  }
}
