@testable import RuleSteward
import XCTest

/// Areas (0.0.67): a hit with a splash
/// also catches the others of its
/// target's side standing near.
final class SplashTests: XCTestCase {
  /// A hit across the arena that splashes
  /// half of itself a metre round.
  private let blast = Ability(
    "Blast",
    power: 100,
    kind: .shock,
    discipline: .unarmed,
    reach: Fixtures.far,
    inflicts: .shocked,
    splash: Splash(radius: 100, percent: 50)
  )

  /// A, with the blast, beside foes B and
  /// D; foe E stands 5 m off.
  private func battle() -> Battle {
    let near = Point(x: 300, y: 400)
    return Battle(
      party: [
        Fixtures.unit(
          "A", abilities: [blast]
        ),
      ],
      foes: [
        Fixtures.unit("B"),
        Fixtures.unit("D"),
        Fixtures.unit("E"),
      ],
      places: [
        near, near, near,
        Point(x: 800, y: 400),
      ]
    )
  }

  /// The target takes it whole, the foe
  /// beside it half, with the status too;
  /// the foe far off and the actor,
  /// though it stands in it, nothing.
  func testCatchesTheNear() throws {
    var battle = battle()
    try battle.act(0, on: 1)
    let lost = battle.units.map {
      1000 - $0.layers[0]
    }
    XCTAssertEqual(lost, [0, 93, 46, 0])
    XCTAssertTrue(
      battle.units[2].has(.shocked)
    )
    XCTAssertEqual(
      Fixtures.lines(battle).suffix(3),
      [
        "  The blast catches D",
        "  D's Hide -46 (954)",
        "  D is Shocked (2 turns)",
      ]
    )
  }

  /// The forecast says what the area
  /// does to each unit it catches.
  func testForecast() throws {
    let forecast = try battle()
      .forecast(0, on: 1)
    XCTAssertEqual(forecast.strike?.hit, 1)
    XCTAssertEqual(
      forecast.splashes.map(\.hit), [2]
    )
    XCTAssertEqual(
      forecast.splashes.first?.losses,
      [Loss(layer: 0, lost: 46, left: 954)]
    )
    XCTAssertEqual(
      forecast.splashes.first?.inflicts,
      .shocked
    )
  }
}
