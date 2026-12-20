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

  /// The fire is out for a unit whose
  /// turn comes exactly as it ends,
  /// before that turn begins; a tick
  /// sooner, it still burns that turn,
  /// and is out after it.
  func testOutAsTheTurnComes() throws {
    for early in [0, 1] {
      var fight = battle()
      try fight.use(0, on: 1)
      let ends = fight.tick + 300
      fight.units[1].nextTurn = ends - early
      while fight.next == 0 {
        try fight.endTurn()
      }
      XCTAssertEqual(
        fight.arena.ground(at: spot)?.name,
        early == 0 ? "Ash" : "Burning reeds"
      )
      try fight.endTurn()
      let burned = Fixtures.lines(fight)
        .contains {
          $0.contains("B is burned")
        }
      XCTAssertEqual(burned, early == 1)
      XCTAssertEqual(
        fight.arena.ground(at: spot)?.name,
        "Ash"
      )
    }
  }

  /// Raised ground never changes, and
  /// nothing turns into raised ground:
  /// the arena works out what platforms
  /// block once.
  func testOnlyGroundLevel() throws {
    let lifts = Change(
      on: .burn,
      to: "Mound",
      footing: .raised(100),
      lasts: 300,
      after: "Ash"
    )
    let grounds = [
      Ground(
        x: 1250,
        y: 350,
        width: 100,
        height: 100,
        name: "Deck",
        footing: .raised(100),
        changes: [.alight]
      ),
      Ground(
        x: 1250,
        y: 350,
        width: 100,
        height: 100,
        name: "Reeds",
        footing: .plain,
        changes: [lifts]
      ),
    ]
    for ground in grounds {
      var fight = Fixtures.field(
        [ground],
        party: Fixtures.unit(
          "A",
          abilities: [
            Fixtures.hit(
              "Flame", power: 10, kind: .burn
            ),
          ]
        )
      )
      try fight.use(0, on: 1)
      XCTAssertEqual(
        fight.arena.ground(at: spot), ground
      )
    }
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
