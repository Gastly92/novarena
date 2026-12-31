@testable import Novarena
import RuleSteward
import XCTest

/// The fen's ground on screen: what the
/// battle info explains, and the fight at
/// Home fought there.
@MainActor
final class GroundTests: XCTestCase {
  /// One of each kind, in order: the bog,
  /// then the reeds and the vents (two
  /// patches each, one name).
  func testKinds() {
    XCTAssertEqual(
      Ground.kinds(in: .fen).map(\.name),
      ["Bog", "Reeds", "Vents"]
    )
    XCTAssertTrue(
      Ground.kinds(in: .open).isEmpty
    )
  }

  /// What each kind does.
  func testSays() {
    XCTAssertEqual(
      Footing.rough(200).says(at: .full),
      """
      Slow going: crossing it takes 200% \
      of the usual movement
      """
    )
    XCTAssertEqual(
      Footing.burning(600).says(
        at: Intensity(rounds: 92)
      ),
      """
      Burns whoever comes onto it or ends a \
      turn there: 552 fire damage, before \
      layers
      """
    )
    XCTAssertEqual(
      Footing.raised(100).says(at: .full),
      """
      Raised 100 cm: climbing on costs 100 \
      more movement, and large units \
      can't; ranged skills reach that \
      much further down from it, and \
      melee reaches up or down only from \
      close by
      """
    )
  }

  /// Reeds say they're plain and what a
  /// burn does to them, on a tap too
  /// (0.0.71).
  func testReacts() {
    let lines = [
      "Plain ground",
      """
      A burn landing on a unit standing on \
      it turns it to Burning reeds; rounds \
      it lasts: 3
      """,
    ]
    XCTAssertEqual(
      Arena.fen.grounds[1]
        .says(at: .full),
      lines
    )
    let fen = Fight(stage: .fen)
    fen.moving = false
    fen.tap(Point(x: 550, y: 400))
    let says = lines.joined(separator: ". ")
    XCTAssertEqual(
      fen.note, "Reeds: \(says)"
    )
  }

  /// A lineup starts among the pillars;
  /// the fen stage's plan stops short in
  /// the bog.
  func testFen() {
    let arena = Lineup().fight().battle
      .arena
    XCTAssertTrue(arena.grounds.isEmpty)
    XCTAssertEqual(arena.walls.count, 4)
    let fight = Fight(stage: .fen)
    XCTAssertNotNil(fight.ghost)
  }
}
