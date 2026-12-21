@testable import RuleSteward
import XCTest

/// The tactical mind takes a stance that
/// makes it hit harder before its main
/// action (0.0.76).
final class OpeningTests: XCTestCase {
  /// Hunter's Focus, as a test bonus.
  private let focus = Ability(
    "Focus",
    power: 0,
    kind: .boon,
    discipline: .unarmed,
    bonus: Bonus("focus"),
    grants: .focused
  )

  /// A (with `abilities`, staying put)
  /// against B.
  private func duel(
    _ abilities: [Ability]
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A", move: 0, abilities: abilities
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)]
    )
  }

  /// With a stance that makes it hit
  /// harder, it takes it first, and the
  /// hit lands a quarter harder; once
  /// focused, it just hits.
  func testOpensWithStance() throws {
    var battle = duel([
      Fixtures.hit("Shot", power: 100),
      focus,
    ])
    let turn = try XCTUnwrap(
      battle.tacticalChoice
    )
    XCTAssertEqual(
      turn.opens, [Action(1, on: 0)]
    )
    let plain = try battle.forecast(
      Turn(action: turn.action)
    )
    let primed = try battle.forecast(turn)
    XCTAssertEqual(
      primed.strike?.losses.first?.lost,
      (plain.strike?.losses.first?.lost ?? 0)
        * 125 / 100
    )
    try battle.use(1, on: 0)
    XCTAssertEqual(
      battle.tacticalChoice?.opens, []
    )
  }

  /// A stance before a skill with no
  /// target counts in what it shows.
  func testOpensBeforeSweep() throws {
    let battle = duel([
      Ability(
        "Slam",
        power: 10,
        kind: .crush,
        discipline: .unarmed,
        reach: Fixtures.far,
        aim: .around
      ),
      focus,
    ])
    let slam = Action(0, on: 0)
    let plain = try battle.forecast(
      Turn(action: slam)
    )
    let primed = try battle.forecast(Turn(
      opens: [Action(1, on: 0)],
      action: slam
    ))
    XCTAssertEqual(
      plain.splashes.first?.losses.first?
        .lost,
      9
    )
    XCTAssertEqual(
      primed.splashes.first?.losses.first?
        .lost,
      11
    )
  }

  /// A bonus that shelters isn't an
  /// opening.
  func testShelterIsNoOpening() {
    let shroud = Ability(
      "Shroud",
      power: 0,
      kind: .boon,
      discipline: .unarmed,
      bonus: Bonus("shroud"),
      grants: .shrouded
    )
    let battle = duel([
      Fixtures.poke, shroud,
    ])
    XCTAssertEqual(
      battle.tacticalChoice?.opens, []
    )
  }
}
