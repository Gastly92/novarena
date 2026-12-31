@testable import RuleSteward
import XCTest

/// Coming onto burning ground: walking
/// in, crossing it, falling in it and
/// being pushed onto it.
final class FireTests: XCTestCase {
  private let start = Point(x: 300, y: 400)
  private let inside = Point(x: 450, y: 400)
  private let past = Point(x: 550, y: 400)

  /// Fire from wall to wall, 400-500
  /// across, of `power`, with reeds
  /// right after it.
  private func band(
    _ power: Int
  ) -> [Ground] {
    let fire = Ground(
      x: 400,
      y: 0,
      width: 100,
      height: 800,
      name: "Vents",
      footing: .burning(power)
    )
    let reeds = Ground(
      x: 501,
      y: 0,
      width: 100,
      height: 800,
      name: "Reeds",
      footing: .plain,
      changes: [.alight]
    )
    return [fire, reeds]
  }

  /// How often `name` was burned by the
  /// ground.
  private func burns(
    _ battle: Battle,
    _ name: String = "A"
  ) -> Int {
    battle.log.filter {
      $0 == .burns(name, ground: "Vents")
    }.count
  }

  /// A spot in the fire, for a unit that
  /// falls there.
  private func fell(
    _ battle: Battle, _ id: Int = 0
  ) -> Bool {
    !battle.units[id].isUp
      && battle.arena.burns(
        battle.units[id].place
      )
  }

  /// Walking in burns, and ending the
  /// turn there burns again; a step
  /// within it, or out, doesn't.
  func testWalksIn() throws {
    var battle = Fixtures.field(
      band(40), at: start
    )
    try battle.move(to: inside)
    XCTAssertEqual(burns(battle), 1)
    XCTAssertEqual(
      battle.units[0].place, inside
    )
    try battle.move(
      to: Point(x: 460, y: 400)
    )
    XCTAssertEqual(burns(battle), 1)
    try battle.endTurn()
    XCTAssertEqual(burns(battle), 2)
    var out = Fixtures.field(
      band(40), at: inside
    )
    try out.move(to: past)
    XCTAssertEqual(burns(out), 0)
  }

  /// With no way round, crossing burns
  /// once, where the fire is: the reeds
  /// it stops in don't catch.
  func testCrosses() throws {
    var battle = Fixtures.field(
      band(40), at: start
    )
    try battle.move(to: past)
    XCTAssertEqual(burns(battle), 1)
    XCTAssertEqual(
      battle.units[0].place, past
    )
    XCTAssertEqual(
      battle.arena.grounds[1].name, "Reeds"
    )
  }

  /// Two fires on one leg burn in the
  /// order walked, not listed.
  func testCrossesTwo() throws {
    let embers = Ground(
      x: 510,
      y: 0,
      width: 20,
      height: 800,
      name: "Embers",
      footing: .burning(10)
    )
    var battle = Fixtures.field(
      [embers, band(40)[0]], at: start
    )
    try battle.move(to: past)
    XCTAssertEqual(
      battle.log.filter {
        if case .burns = $0 {
          return true
        }
        return false
      },
      [
        .burns("A", ground: "Vents"),
        .burns("A", ground: "Embers"),
      ]
    )
  }

  /// A walk goes round the fire if the
  /// movement allows, else through it.
  func testGoesRound() throws {
    let vents = [Fixtures.vents]
    var round = Fixtures.field(
      vents,
      party: Fixtures.unit("A", move: 400),
      at: start
    )
    let legs = try XCTUnwrap(
      round.path(to: past)
    )
    XCTAssertGreaterThan(legs.count, 1)
    try round.move(to: past)
    XCTAssertEqual(burns(round), 0)
    var short = Fixtures.field(
      vents,
      party: Fixtures.unit("A", move: 251),
      at: start
    )
    XCTAssertEqual(
      short.path(to: past), [past]
    )
    try short.move(to: past)
    XCTAssertEqual(burns(short), 1)
  }

  /// A, weak, by a deadly fire, with E on
  /// its side and B past the fire.
  private func deadly() -> Battle {
    let extra = Ability(
      "Extra",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      bonus: Bonus("extra"),
      reach: Fixtures.far
    )
    let jab = Fixtures.hit("Jab", power: 10)
    return Battle(
      party: [
        Fixtures.unit(
          "A",
          hide: 100,
          abilities: [jab, extra]
        ),
        Fixtures.unit("E", speed: 60),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      arena: Arena(
        width: 1500,
        height: 800,
        grounds: band(5000)
      ),
      places: [
        start,
        Point(x: 100, y: 100),
        Point(x: 1300, y: 400),
      ]
    )
  }

  /// Knocked out on the way in, it falls
  /// in the fire and its turn is over: no
  /// strike, no bonus, and the next unit
  /// starts afresh.
  func testFalls() throws {
    let battle = deadly()
    let strike = Turn(
      before: past, action: Action(0, on: 2)
    )
    XCTAssertEqual(
      battle.plainBonuses(after: strike), []
    )
    XCTAssertGreaterThan(
      battle.toll(
        of: past, to: battle.units[0]
      ),
      4000
    )
    for turn in [strike, Turn(after: past)] {
      var after = battle
      try after.act(turn)
      XCTAssertTrue(fell(after))
      XCTAssertNil(after.winner)
      XCTAssertEqual(after.next, 1)
      XCTAssertNil(after.progress)
      XCTAssertEqual(
        after.units[2].layers, [1000]
      )
    }
  }

  /// A and B are tied for the turn, A's
  /// first as the party's: burned, it has
  /// less left than B, and the turn is
  /// still A's until it ends.
  func testKeepsItsTurn() throws {
    var battle = Fixtures.field(
      band(40),
      foe: Fixtures.unit("B"),
      at: start
    )
    XCTAssertEqual(battle.next, 0)
    try battle.move(to: inside)
    XCTAssertLessThan(
      battle.units[0].percent, 100
    )
    XCTAssertEqual(battle.next, 0)
    try battle.endTurn()
    XCTAssertEqual(battle.next, 1)
  }

  /// The last of its side falling in the
  /// fire ends the battle, said once.
  func testFallsLast() throws {
    var battle = Fixtures.field(
      band(5000), at: start
    )
    try battle.act(Turn(before: past))
    XCTAssertTrue(fell(battle))
    XCTAssertEqual(
      battle.log.suffix(2),
      [.out("A"), .wins(.foes)]
    )
  }

  /// Pushed onto it, a unit burns there
  /// and then; a push past it burns too,
  /// and one it can't survive ends the
  /// battle, said once.
  func testPushedIn() throws {
    let shove = Ability(
      "Shove",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      reach: Fixtures.far,
      push: 100
    )
    for power in [40, 5000] {
      var battle = Fixtures.field(
        band(power),
        party: Fixtures.unit(
          "A", abilities: [shove]
        ),
        at: Point(x: 200, y: 400),
        end: Point(x: 350, y: 400)
      )
      try battle.act(0, on: 1)
      XCTAssertEqual(burns(battle, "B"), 1)
      XCTAssertEqual(
        fell(battle, 1), power == 5000
      )
      XCTAssertEqual(
        battle.log.filter {
          $0 == .wins(.party)
        }.count,
        power == 5000 ? 1 : 0
      )
    }
  }
}
