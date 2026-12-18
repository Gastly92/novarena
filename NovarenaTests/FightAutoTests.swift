@testable import Novarena
import RuleSteward
import XCTest

/// Auto battle (from 0.0.56): the party
/// plays itself, by default; the
/// commander stays the player's.
@MainActor
final class FightAutoTests: XCTestCase {
  /// On by default, read back as saved;
  /// off for the screens played by hand.
  func testSetting() {
    XCTAssertTrue(Settings().autoParty)
    XCTAssertFalse(Settings.manual.autoParty)
    let defaults = AppLaunch.clean(
      "auto.test"
    )
    defaults.set(
      false, forKey: Settings.autoKey
    )
    XCTAssertFalse(
      Settings(defaults).autoParty
    )
  }

  /// Watching, Gerald's turn is played
  /// (no commands, nothing to plan), and
  /// the turns play on, a step after each
  /// pause, until the battle is over (the
  /// sample battle has no commander).
  func testPlaysOn() async {
    let fight = Fight(stage: .watching)
    XCTAssertEqual(
      fight.actor?.side, .party
    )
    XCTAssertTrue(fight.isPlayed)
    XCTAssertTrue(fight.playsOn)
    let before = fight.battle
    fight.place(Point(x: 450, y: 200))
    XCTAssertNil(fight.ghost)
    XCTAssertGreaterThanOrEqual(
      fight.pause(at: 0), 0.7
    )
    let first = fight.battle.log.count
    fight.foesGo()
    fight.skip()
    // Once the screen has gone, nothing.
    await fight.playOn(
      now: { 0 },
      wait: { _ in false }
    )
    XCTAssertEqual(
      fight.battle.log.count, first
    )
    await fight.playOn(
      now: { 0 },
      wait: { _ in true }
    )
    XCTAssertNotNil(fight.outcome)
    XCTAssertFalse(fight.playsOn)
    XCTAssertNotEqual(
      fight.battle.log.count,
      before.log.count
    )
  }

  /// A battle with a commander stops at
  /// its turn: the player's.
  func testStopsForTheCommander() async {
    let fight = Fight(
      party: [.gerald, .maren],
      foes: [.oswin, .ashka]
    )
    await fight.playOn(
      now: { 0 },
      wait: { _ in true }
    )
    XCTAssertTrue(
      fight.isCommanding
        || fight.outcome != nil
    )
  }
}
