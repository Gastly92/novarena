@testable import RuleSteward
import XCTest

/// Fire on the way that knocks a unit out:
/// what it does to the turn, and what a
/// forecast says of it.
final class FallTests: XCTestCase {
  private let start = Point(x: 300, y: 400)
  private let past = Point(x: 550, y: 400)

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
        grounds: [
          Ground(
            x: 400,
            y: 0,
            width: 100,
            height: 800,
            name: "Vents",
            footing: .burning(5000)
          ),
        ]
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
      XCTAssertFalse(after.units[0].isUp)
      XCTAssertTrue(after.arena.burns(
        after.units[0].place
      ))
      XCTAssertNil(after.winner)
      XCTAssertEqual(after.next, 1)
      XCTAssertNil(after.progress)
      XCTAssertEqual(
        after.units[2].layers, [1000]
      )
    }
  }

  /// No forecast of a skill it wouldn't
  /// live to use (Dot's review): it says
  /// it falls, or, for an ally, that it's
  /// no target. The walk alone has one,
  /// the unit gone from the queue.
  func testForecastsNoSkill() throws {
    let battle = deadly()
    XCTAssertTrue(
      battle.falls(walkingTo: past)
    )
    XCTAssertFalse(battle.falls(
      walkingTo: Point(x: 320, y: 400)
    ))
    for (target, why) in [
      (2, Mistake.falls), (1, .badTarget),
    ] {
      Fixtures.expect(why) {
        _ = try battle.forecast(Turn(
          before: past,
          action: Action(0, on: target)
        ))
      }
    }
    let walk = try battle.forecast(
      Turn(before: past)
    )
    XCTAssertNil(walk.strike)
    XCTAssertFalse(walk.queue.contains(0))
  }
}
