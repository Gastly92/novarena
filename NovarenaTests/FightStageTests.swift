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

  /// Each card screen shows its unit:
  /// Ashka with the strike planned on
  /// her, Oswin exposed, Oswin knocked
  /// out, Gerald warded.
  func testCards() throws {
    let card = try XCTUnwrap(
      Fight.Stage.card(.battleCard)
    )
    XCTAssertEqual(card.stage, .planned)
    let planned = Fight(stage: card.stage)
    XCTAssertEqual(planned.aimed?.target, 2)
    XCTAssertEqual(card.id, 2)
    let bare = try unit(.battleCardExposed)
    XCTAssertTrue(bare.isExposed)
    let out = try unit(.battleCardOut)
    XCTAssertFalse(out.isUp)
    let ward = try unit(.battleCardWard)
    XCTAssertGreaterThan(ward.wards, 0)
    XCTAssertNil(Fight.Stage.card(.battle))
  }

  /// A card screen's fight opens with its
  /// unit's card up; other screens have
  /// none.
  func testCardFights() throws {
    let fight = try XCTUnwrap(
      Fight.withCard(.battleCardExposed)
    )
    XCTAssertTrue(fight.showsCard)
    XCTAssertEqual(fight.card, 1)
    XCTAssertNil(Fight.withCard(.battle))
  }

  /// The unit card screen `screen` shows.
  private func unit(
    _ screen: ScreenID
  ) throws -> BattleUnit {
    let card = try XCTUnwrap(
      Fight.Stage.card(screen)
    )
    let fight = Fight(stage: card.stage)
    return fight.battle.units[card.id]
  }

  /// Ten turns in, Ashka is knocked out
  /// and Oswin exposed, and it's his
  /// turn. The arena rims him red, and
  /// him alone.
  func testExposed() {
    let fight = Fight(stage: .exposed)
    let bare = fight.battle.units.filter {
      $0.isUp && $0.isExposed
    }
    let names = bare.map(\.unit.name)
    XCTAssertEqual(names, ["Oswin"])
    XCTAssertEqual(fight.actor?.id, 1)
    let rimmed = fight.drawing.tokens
      .filter(\.exposed).map(\.id)
    XCTAssertEqual(rimmed, bare.map(\.id))
  }

  /// Ashka tapped on Gerald's commands:
  /// she's picked, shown at the top, not
  /// on the card.
  func testTapped() {
    let fight = Fight(stage: .tapped)
    XCTAssertEqual(fight.picked?.id, 2)
    XCTAssertEqual(fight.level, .commands)
    XCTAssertFalse(fight.picksInCard)
  }

  /// At the end, Gerald stands; Oswin
  /// and both foes have fallen (from
  /// 0.0.49: the foes won, before a
  /// broken body knocked out).
  func testFallen() {
    let end = Fight(stage: .end)
    XCTAssertEqual(
      end.fallen.map(\.unit.name),
      ["Oswin", "Ashka", "Kestrel-9"]
    )
    let foes = end.standing(.foes)
    XCTAssertTrue(foes.isEmpty)
    let party = end.standing(.party)
    XCTAssertEqual(
      party.map(\.unit.name), ["Gerald"]
    )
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
