@testable import RuleSteward
import XCTest

/// Burning ground burns whoever ends a
/// turn on it (coming onto it:
/// `FireTests`); the AI keeps off it, and
/// out of the mud.
final class BurnTests: XCTestCase {
  private let mud = Fixtures.mud
  private let vents = Fixtures.vents

  /// Ending a turn on the vents burns:
  /// 40 at the first round's 92%, 36,
  /// and flesh burns worse.
  func testBurns() throws {
    var fire = Fixtures.field(
      [vents], at: Point(x: 450, y: 400)
    )
    try fire.endTurn()
    XCTAssertEqual(
      fire.log.suffix(2).map(\.description),
      [
        "  A is burned by the Vents",
        "  A's Hide -46 (954)",
      ]
    )
  }

  /// A ward is for attacks: the ground
  /// and a burn go past it and use none
  /// of it, and the next hit is soaked.
  func testPastWards() throws {
    var fire = Fixtures.field(
      [vents],
      party: Fixtures.unit("A"),
      at: Point(x: 450, y: 400)
    )
    fire.units[0].wards = 3
    fire.grant(.burning, to: 0)
    try fire.endTurn()
    XCTAssertEqual(fire.units[0].wards, 3)
    XCTAssertLessThan(
      fire.units[0].layers[0], 1000 - 150
    )
    let left = fire.units[0].layers
    fire.strike(
      0, by: 100, with: Fixtures.poke
    )
    XCTAssertEqual(fire.units[0].wards, 2)
    XCTAssertEqual(
      fire.units[0].layers, left
    )
  }

  /// Burned out with nobody else up: the
  /// foes win.
  func testBurnedOut() throws {
    var fire = Fixtures.field(
      [vents],
      party: Fixtures.unit("A", hide: 0),
      at: Point(x: 450, y: 400)
    )
    try fire.endTurn()
    XCTAssertEqual(fire.winner, .foes)
    XCTAssertEqual(
      fire.log.last?.description,
      "The foes win"
    )
  }

  /// The AI walks round the mud, and
  /// never stops on the vents.
  func testAIAvoids() throws {
    let jab = Fixtures.hit(
      "Jab", power: 10, reach: .melee(50)
    )
    let party = Fixtures.unit(
      "A", abilities: [jab]
    )
    var mired = Fixtures.field(
      [mud],
      party: party,
      at: Point(x: 400, y: 400)
    )
    let turn = try XCTUnwrap(
      mired.choice(by: .basic)
    )
    let spot = try XCTUnwrap(turn.before)
    XCTAssertEqual(
      mired.arena.pace(at: spot), 100
    )
    try mired.act(turn)
    var fire = Fixtures.field(
      [vents],
      party: party,
      at: Point(x: 200, y: 400)
    )
    let hot = try XCTUnwrap(
      fire.choice(by: .basic)
    )
    let stop = try XCTUnwrap(hot.before)
    XCTAssertFalse(fire.arena.burns(stop))
    try fire.act(hot)
  }

  /// With no way round the fire, and the
  /// only spots B is in reach from in it,
  /// A strikes from there.
  func testStrikesFromTheFire() throws {
    let jab = Fixtures.hit(
      "Jab", power: 10, reach: .melee(50)
    )
    let band = Ground(
      x: 400,
      y: 0,
      width: 100,
      height: 800,
      name: "Vents",
      footing: .burning(40)
    )
    var fire = Fixtures.field(
      [band],
      party: Fixtures.unit(
        "A", abilities: [jab]
      ),
      at: Point(x: 200, y: 400),
      end: Point(x: 560, y: 400)
    )
    let turn = try XCTUnwrap(
      fire.choice(by: .basic)
    )
    let spot = try XCTUnwrap(turn.before)
    XCTAssertTrue(fire.arena.burns(spot))
    XCTAssertNotNil(turn.action)
    try fire.act(turn)
  }

  /// The fen: the pillars, a bog between
  /// them, vents above and below.
  func testFen() {
    let fen = Arena.fen
    XCTAssertEqual(fen.walls.count, 4)
    XCTAssertEqual(
      fen.ground(at: Point(x: 750, y: 400))?
        .name,
      "Bog"
    )
    XCTAssertTrue(
      fen.burns(Point(x: 750, y: 90))
    )
    XCTAssertTrue(
      fen.burns(Point(x: 750, y: 710))
    )
  }
}
