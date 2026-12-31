@testable import RuleSteward
import XCTest

/// A turn that does nothing.
final class RestTests: XCTestCase {
  /// Doing nothing waits less than any
  /// other turn: a light hit from the
  /// spot, a step, or a bonus alone.
  func testNothingIsQuickest() throws {
    let light = Fixtures.hit(
      "Light", power: 10, weight: .light
    )
    let extra = Ability(
      "Extra",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      bonus: Bonus("extra"),
      reach: Fixtures.far
    )
    let turns = [
      Turn(),
      Turn(action: Action(0, on: 1)),
      Turn(before: Point(x: 310, y: 400)),
      Turn(bonuses: [Action(1, on: 1)]),
    ]
    let waits = try turns.map { turn in
      var battle = Fixtures.field(
        [],
        party: Fixtures.unit(
          "A", abilities: [light, extra]
        )
      )
      let now = battle.units[0].nextTurn
      try battle.act(turn)
      return battle.units[0].nextTurn - now
    }
    XCTAssertEqual(waits, [60, 67, 90, 90])
  }
}
