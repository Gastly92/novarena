@testable import RuleSteward
import XCTest

/// The price list: every unit's skills
/// are at list power, but those named
/// here, off it on purpose.
final class PriceTests: XCTestCase {
  /// Tamsin's knife: a weak fallback for
  /// an archer caught up close.
  private let offList = ["Quickblade": 650]

  func testEverySkillIsAtListPower() {
    for unit in Unit.all {
      for ability in unit.abilities {
        let name = ability.name
        XCTAssertEqual(
          ability.power,
          offList[name] ?? ability.listPower,
          "\(unit.name)'s \(name)"
        )
      }
    }
  }

  /// A plain skill is 1000; a light one
  /// 800; heavy and ranged with a status
  /// for 40 mana, 1534; a ranged bonus
  /// action that strips, for 30 mana,
  /// 705; ranged with a status for 50
  /// charge, 1060.
  func testListPower() {
    let powers = [
      Unit.rosie.abilities[0],
      Unit.oswin.abilities[0],
      Unit.rosie.abilities[1],
      Unit.maren.abilities[2],
      Unit.kestrel.abilities[1],
    ].map(\.listPower)
    XCTAssertEqual(
      powers, [1000, 800, 1534, 705, 1060]
    )
  }
}
