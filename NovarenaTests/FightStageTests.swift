@testable import Novarena
import RuleSteward
import XCTest

/// The sample battle's stages, for the
/// screens, and who's up or down in them.
@MainActor
final class FightStageTests: XCTestCase {
  /// Each battle screen has its stage; the
  /// others none.
  func testStagesByScreen() {
    XCTAssertEqual(
      Fight.Stage(screen: .battleEnd), .end
    )
    XCTAssertNil(Fight.Stage(screen: .home))
  }

  /// Eleven turns in, Oswin is exposed
  /// (by Ashka's claw), and it's his
  /// turn.
  func testExposed() {
    let fight = Fight(stage: .exposed)
    let bare = fight.battle.units.filter {
      $0.isUp && $0.isExposed
    }
    let names = bare.map(\.unit.name)
    XCTAssertEqual(names, ["Oswin"])
    XCTAssertEqual(fight.actor?.id, 1)
  }

  /// At the end, the foes both stand;
  /// the party has fallen.
  func testFallen() {
    let end = Fight(stage: .end)
    XCTAssertEqual(
      end.fallen.map(\.unit.name),
      ["Gerald", "Oswin"]
    )
    let foes = end.standing(.foes)
    XCTAssertEqual(
      foes.map(\.unit.name),
      ["Ashka", "Kestrel-9"]
    )
    let party = end.standing(.party)
    XCTAssertTrue(party.isEmpty)
  }

  /// Three Geralds beat Maren: the party
  /// wins.
  func testPartyWins() {
    let fight = Fight(
      party: [.gerald, .gerald, .gerald],
      foes: [.maren]
    )
    fight.play(200)
    XCTAssertEqual(
      fight.outcome, "The party wins"
    )
  }
}
