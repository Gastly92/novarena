@testable import RuleSteward
import XCTest

/// Ground that reacts (0.0.71): a burn
/// landing on someone in the reeds sets
/// them alight for a while.
final class ReactTests: XCTestCase {
  /// Reeds under where the foe stands.
  private let reeds = Ground(
    x: 1250,
    y: 350,
    width: 100,
    height: 100,
    name: "Reeds",
    footing: .plain,
    changes: [.alight]
  )
  private let spot = Point(x: 1300, y: 400)

  /// A, with a far burn and a far poke,
  /// against B (slow, 9000 of hide) in
  /// the reeds.
  private func battle() -> Battle {
    let flame = Fixtures.hit(
      "Flame", power: 10, kind: .burn
    )
    return Fixtures.field(
      [reeds],
      party: Fixtures.unit(
        "A",
        abilities: [flame, Fixtures.poke]
      ),
      foe: Fixtures.unit(
        "B", speed: 50, hide: 9000
      )
    )
  }

  /// A burn on a unit in the reeds sets
  /// them alight, said in the log, even
  /// through a ward; another kind
  /// doesn't. Whoever ends a turn in
  /// them burns.
  func testCatchesFire() throws {
    var fight = battle()
    fight.units[1].wards = 1
    try fight.use(0, on: 1)
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2).first,
      "  Ground: Reeds → Burning reeds"
    )
    let ground = fight.arena.ground(at: spot)
    XCTAssertEqual(
      ground?.name, "Burning reeds"
    )
    XCTAssertEqual(
      ground?.footing, .burning(300)
    )
    XCTAssertEqual(ground?.rise, 0)
    for _ in 0..<3 {
      try fight.endTurn()
    }
    XCTAssertTrue(
      Fixtures.lines(fight).contains(
        "  B is burned by the Burning reeds"
      )
    )
    var plain = battle()
    try plain.use(1, on: 1)
    XCTAssertEqual(
      plain.arena.ground(at: spot), reeds
    )
  }

  /// After three rounds the fire is out:
  /// ash, plain ground that burns no one
  /// and won't light again.
  func testBurnsOut() throws {
    var fight = battle()
    try fight.use(0, on: 1)
    for _ in 0..<8 {
      try fight.endTurn()
    }
    XCTAssertTrue(
      Fixtures.lines(fight).contains(
        "  Ground: Burning reeds → Ash"
      )
    )
    let ash = fight.arena.ground(at: spot)
    XCTAssertEqual(ash?.name, "Ash")
    XCTAssertEqual(ash?.footing, .plain)
    XCTAssertEqual(ash?.rise, 0)
    let before = fight.log.count
    while fight.next != 0 {
      try fight.endTurn()
    }
    try fight.use(0, on: 1)
    XCTAssertFalse(
      Fixtures.lines(fight)
        .dropFirst(before)
        .contains { $0.contains("Ground") }
    )
  }
}
