@testable import RuleSteward
import XCTest

/// The stand-in AI's plain choices.
final class TacticTests: XCTestCase {
  /// Melee, half a metre edge to edge.
  private let jab = Ability(
    "Jab",
    power: 10,
    kind: .crush,
    discipline: .unarmed
  )

  /// The plain choice picks a foe it can
  /// reach this turn over a bigger hit it
  /// can't.
  func testPlainChoicePrefersReach() {
    let big = Ability(
      "Big",
      power: 90,
      kind: .crush,
      discipline: .unarmed
    )
    let battle = Battle(
      party: [
        Fixtures.unit(
          "A", abilities: [jab, big]
        ),
      ],
      foes: [
        Fixtures.unit("Far", speed: 50),
        Fixtures.unit(
          "Near", speed: 50, size: .huge
        ),
      ],
      places: [
        Point(x: 100, y: 400),
        Point(x: 1100, y: 400),
        Point(x: 500, y: 400),
      ]
    )
    let choice = battle.plainChoice
    XCTAssertEqual(
      choice?.action, Action(1, on: 2)
    )
  }

  /// A knockout beats any amount of wear:
  /// an exposed foe is finished first.
  func testFinishesTheExposed() {
    let battle = Battle(
      party: [Fixtures.unit("A")],
      foes: [
        Fixtures.unit("Whole", speed: 50),
        Fixtures.unit(
          "Bare", speed: 50, hide: 0
        ),
      ],
      places: Fixtures.together(3)
    )
    XCTAssertEqual(
      battle.plainChoice?.action,
      Action(0, on: 2)
    )
  }

  /// After its main action, a unit adds
  /// the bonus actions it can: Gerald's
  /// Judgement Thrust (1600 beats Holy
  /// Blade's 1000, even from the front),
  /// then his Hilt of Dawn.
  func testUsesBonuses() {
    let battle = Battle(
      party: [.gerald],
      foes: [
        Fixtures.unit(
          "B", speed: 50, hide: 3000
        ),
      ],
      places: Fixtures.together(2)
    )
    let choice = battle.plainChoice
    XCTAssertEqual(
      choice?.action, Action(1, on: 1)
    )
    XCTAssertEqual(
      choice?.bonuses, [Action(2, on: 1)]
    )
  }

  /// With two foes alike in reach, the
  /// plain choice still adds its bonus
  /// hit, on the one it would wear most
  /// (the first, on a tie).
  func testBonusOnTwoFoes() {
    let extra = Ability(
      "Extra",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      bonus: Bonus("extra"),
      reach: Fixtures.far
    )
    let battle = Battle(
      party: [
        Fixtures.unit(
          "A",
          abilities: [Fixtures.poke, extra]
        ),
      ],
      foes: [
        Fixtures.unit("B", speed: 50),
        Fixtures.unit("C", speed: 50),
      ],
      places: Fixtures.together(3)
    )
    let turn = battle.plainChoice
    XCTAssertEqual(turn?.bonuses.count, 1)
  }

  /// No bonus with none to hit: one out of
  /// reach, one it can't pay for.
  func testNoBonus() {
    let short = Ability(
      "Short",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      bonus: Bonus("short"),
      reach: .melee(1)
    )
    let dear = Ability(
      "Dear",
      power: 10,
      kind: .crush,
      discipline: .unarmed,
      costs: [.stamina: 50],
      bonus: Bonus("dear"),
      reach: Fixtures.far
    )
    let far = Battle(
      party: [
        Fixtures.unit(
          "A",
          abilities: [
            Fixtures.poke, short, dear,
          ]
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [
        Point(x: 400, y: 400),
        Point(x: 1100, y: 400),
      ]
    )
    XCTAssertEqual(
      far.plainChoice?.bonuses, []
    )
  }
}
