@testable import Novarena
import RuleSteward
import XCTest

/// Cones and lines (0.0.96): Isolde's
/// Frost Breath, at (800, 300) with
/// Wren beside her at (880, 380), and
/// Axiom's Photon Cannon.
@MainActor
final class FightShapeTests: XCTestCase {
  private let wren = Point(x: 880, y: 380)

  /// The stage: Frost Breath planned
  /// toward Wren, in reach from where
  /// Isolde stands, its fan drawn, Wren
  /// caught; used, it lands on her.
  func testBreath() {
    let fight = Fight(stage: .breathing)
    XCTAssertEqual(fight.actor?.id, 1)
    XCTAssertEqual(fight.chosen, 4)
    XCTAssertEqual(
      fight.aimed, Action(4, on: 1, at: wren)
    )
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.canUse)
    XCTAssertEqual(
      fight.useTitle, "Use Frost Breath"
    )
    XCTAssertEqual(
      fight.rowPreview(4).first,
      "The blast catches Wren"
    )
    let drawing = fight.drawing
    XCTAssertEqual(drawing.shape.count, 10)
    XCTAssertEqual(
      drawing.shape.first,
      Point(x: 800, y: 300)
    )
    XCTAssertNil(drawing.blast)
    XCTAssertTrue(fight.spotted(4))
    XCTAssertFalse(fight.spotted(0))
    XCTAssertFalse(fight.spotted(9))
    XCTAssertFalse(fight.spotted(nil))
    XCTAssertTrue(fight.inReach(3))
    XCTAssertFalse(fight.inReach(2))
    let before = fight.battle.units[3].layers
    fight.use()
    XCTAssertNotEqual(
      fight.battle.units[3].layers, before
    )
    XCTAssertTrue(
      fight.drawing.shape.isEmpty
    )
  }

  /// A tap on the ground turns it that
  /// way: north, it catches nobody, so
  /// it's out of reach, with no walk
  /// planned and none to get in reach
  /// by; back toward Wren, it's in
  /// reach again. Cancelled, the hint
  /// asks for a spot.
  func testTurnsIt() {
    let fight = Fight(stage: .breathing)
    let north = Point(x: 800, y: 100)
    fight.tap(north)
    XCTAssertEqual(fight.aimed?.spot, north)
    XCTAssertFalse(fight.canUse)
    XCTAssertNil(fight.ghost)
    XCTAssertEqual(
      fight.reachSays, "Out of reach"
    )
    XCTAssertFalse(fight.canGetInReach)
    XCTAssertEqual(
      fight.drawing.shape.count, 10
    )
    fight.tap(Point(x: 1000, y: 500))
    XCTAssertTrue(fight.canUse)
    fight.cancel()
    XCTAssertEqual(
      fight.useHint,
      """
      Pick a spot: tap the ground, or \
      a unit
      """
    )
  }

  /// Axiom's Photon Cannon, a line, on
  /// Oswin out of reach: a tap on him
  /// plans the walk into reach and aims
  /// it at him; its strip is drawn from
  /// where Axiom would stand.
  func testLineWalksIn() {
    let fight = Fight(
      Battle(
        party: [.axiom], foes: [.oswin]
      ),
      settings: .manual
    )
    fight.choose(1)
    fight.select(1)
    XCTAssertEqual(
      fight.aimed,
      Action(
        1, on: 0, at: Point(x: 1100, y: 400)
      )
    )
    XCTAssertEqual(
      fight.ghost, Point(x: 612, y: 400)
    )
    XCTAssertTrue(fight.canUse)
    XCTAssertEqual(fight.drawing.shape, [
      Point(x: 612, y: 430),
      Point(x: 1062, y: 430),
      Point(x: 1062, y: 370),
      Point(x: 612, y: 370),
    ])
  }

  /// What each says in its Info.
  func testAimLines() {
    typealias Unit = RuleSteward.Unit
    XCTAssertEqual(
      Unit.isolde.abilities[4].aimLine,
      """
      A cone toward a spot: hits every \
      foe in it, out to its reach
      """
    )
    XCTAssertEqual(
      Unit.axiom.abilities[1].aimLine,
      """
      A line 0.6 m wide toward a spot: \
      hits every foe in it, up to the \
      first wall
      """
    )
  }
}
