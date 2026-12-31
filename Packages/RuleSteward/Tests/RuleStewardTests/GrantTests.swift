@testable import RuleSteward
import XCTest

/// Statuses that help (0.0.74): an
/// ability gives one to an ally or its
/// own unit.
final class GrantTests: XCTestCase {
  /// A hit across the arena.
  private let shot = Fixtures.hit(
    "Shot", power: 100
  )

  /// A bonus action giving `status`.
  private func gift(
    _ status: Status
  ) -> Ability {
    Ability(
      status.name,
      power: 0,
      kind: .boon,
      discipline: .unarmed,
      bonus: Bonus(status.name),
      reach: Fixtures.far,
      grants: status
    )
  }

  /// A second stance, and a second
  /// enchantment.
  private let wary = Status(
    "Wary",
    effect: .shelter(50),
    turns: 2,
    kind: .stance
  )
  private let blessed = Status(
    "Blessed",
    effect: .shelter(50),
    turns: 2,
    kind: .enchantment
  )

  /// A (quick, with the shot and each
  /// of `gifts`) and ally E against B.
  private func battle(
    _ gifts: [Status]
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          abilities: [shot]
            + gifts.map(gift)
        ),
        Fixtures.unit("E", speed: 60),
      ],
      foes: [
        Fixtures.unit(
          "B", speed: 50, abilities: [shot]
        ),
      ],
      places: Fixtures.together(3)
    )
  }

  /// A stance is for the unit itself,
  /// and can't be taken again while it
  /// lasts. Focused, its hits do a
  /// quarter more, this turn and the
  /// next; then it wears off.
  func testStance() throws {
    var fight = battle([.focused])
    Fixtures.expect(.badTarget) {
      try fight.use(1, on: 1)
    }
    Fixtures.expect(.badTarget) {
      try fight.use(1, on: 2)
    }
    try fight.use(1, on: 0)
    Fixtures.expect(.badTarget) {
      try fight.use(1, on: 0)
    }
    try fight.act(0, on: 2)
    try fight.act(0, on: 2)
    try fight.act(0, on: 2)
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] A",
        "  A: Focused → A",
        "  A is Focused (2 turns)",
        "  A: Shot → B",
        "  B's Hide -115 (885)",
        "[95] A",
        "  A: Shot → B",
        "  B's Hide -115 (770)",
        "  A is no longer Focused",
        "[140] A",
        "  A: Shot → B",
        "  B's Hide -93 (677)",
      ]
    )
  }

  /// A new stance ends the last.
  func testOneStance() throws {
    var fight = battle([.focused, wary])
    try fight.use(1, on: 0)
    try fight.use(2, on: 0)
    XCTAssertEqual(
      fight.units[0].statuses.map(\.status),
      [wary]
    )
  }

  /// An enchantment goes on an ally, who
  /// then takes less, through its own
  /// next two turns; another enchantment
  /// stacks with it. Not on a foe.
  func testEnchantment() throws {
    var fight = battle([.shrouded, blessed])
    Fixtures.expect(.badTarget) {
      try fight.use(1, on: 2)
    }
    try fight.use(1, on: 1)
    try fight.use(2, on: 1)
    XCTAssertEqual(
      fight.units[1].sheltered, 37
    )
    fight.units[2].nextTurn = 60
    try fight.endTurn()
    try fight.act(0, on: 1)
    XCTAssertEqual(
      fight.units[1].layers, [966]
    )
  }

  /// Given to itself, an enchantment
  /// lasts its next two turns as well:
  /// the turn it's given on doesn't count.
  func testEnchantsItself() throws {
    var fight = battle([.shrouded])
    try fight.use(1, on: 0)
    var left: [Int] = []
    for _ in 0..<3 {
      try fight.act(0, on: 2)
      let turns = fight.units[0].statuses
        .map(\.turns)
      left.append(turns.reduce(0, +))
    }
    XCTAssertEqual(left, [2, 1, 0])
  }

  /// Its forecast says the status it
  /// gives; the plain mind gives it to
  /// the most worn of its side, once.
  func testForecastAndMind() throws {
    var fight = battle([.shrouded])
    let forecast = try fight.forecast(
      1, on: 1
    )
    XCTAssertEqual(
      forecast.strike?.inflicts, .shrouded
    )
    fight.units[1].layers = [500]
    let turn = try XCTUnwrap(
      fight.plainChoice
    )
    XCTAssertEqual(
      turn.bonuses, [Action(1, on: 1)]
    )
  }

  /// The forecast of a status a unit
  /// gives itself is the status, not
  /// what the rest of the turn does to
  /// it (Dot's review): on deadly vents
  /// A would burn out as the turn ends,
  /// but the strike says only Focused.
  func testNotItsOwnTurnsEnd() throws {
    let vents = Ground(
      x: 400,
      y: 350,
      width: 100,
      height: 100,
      name: "Vents",
      footing: .burning(5000)
    )
    let fight = Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          abilities: [shot, gift(.focused)]
        ),
      ],
      foes: [Fixtures.unit("B")],
      arena: Arena(
        width: 1500,
        height: 800,
        grounds: [vents]
      ),
      places: [
        Point(x: 450, y: 400),
        Point(x: 900, y: 400),
      ]
    )
    let seen = try fight.forecast(1, on: 0)
    XCTAssertEqual(seen.winner, .foes)
    XCTAssertEqual(
      seen.strike?.inflicts, .focused
    )
    XCTAssertEqual(seen.strike?.losses, [])
    XCTAssertEqual(
      seen.strike?.knocksOut, false
    )
  }
}
