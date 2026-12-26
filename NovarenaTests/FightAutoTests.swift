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
    XCTAssertEqual(
      fight.pause(at: fight.motion.settles),
      0.2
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

  /// Paused, nothing plays by itself;
  /// Next still takes a step; Play lets
  /// it run on (0.0.56's notes). Fight
  /// again plays on, paused or not.
  func testPauses() async {
    let fight = Fight(stage: .watching)
    fight.paused = true
    XCTAssertFalse(fight.playsOn)
    let first = fight.battle.log.count
    await fight.playOn(
      now: { 0 },
      wait: { _ in true }
    )
    XCTAssertEqual(
      fight.battle.log.count, first
    )
    fight.advance()
    XCTAssertGreaterThan(
      fight.battle.log.count, first
    )
    fight.paused = false
    XCTAssertTrue(fight.playsOn)
    fight.paused = true
    fight.restart()
    XCTAssertFalse(fight.paused)
    XCTAssertTrue(fight.playsOn)
  }

  /// Behind the matchup nothing plays;
  /// Begin (`open`) starts it.
  func testWaitsForBegin() async {
    let fight = Fight(stage: .watching)
    fight.opening = true
    XCTAssertFalse(fight.playsOn)
    let first = fight.battle.log.count
    await fight.playOn(
      now: { 0 },
      wait: { _ in true }
    )
    XCTAssertEqual(
      fight.battle.log.count, first
    )
    fight.open()
    XCTAssertTrue(fight.playsOn)
  }

  /// Next during a wait takes the step;
  /// the wait starts again from it, not
  /// taking another as it ends.
  func testNextRestartsTheWait() async {
    let fight = Fight(stage: .watching)
    let waits = Waits()
    let start = fight.battle.log.count
    await fight.playOn(
      now: { 0 },
      wait: { _ in
        await MainActor.run {
          waits.count += 1
          if waits.count == 1 {
            fight.advance()
            waits.after = fight.battle.log
              .count
          }
          return waits.count == 1
        }
      }
    )
    XCTAssertEqual(waits.count, 2)
    XCTAssertGreaterThan(waits.after, start)
    XCTAssertEqual(
      fight.battle.log.count, waits.after
    )
  }

  /// A party unit playing itself can be
  /// countered by a foe whatever the
  /// party's setting; a foe's spell is
  /// countered only as the setting says.
  func testReactsBothWays() {
    var never = Settings.manual
    never.counters = .never
    var auto = never
    auto.autoParty = true
    let party = Fight(
      Fight.Stage.start.battle,
      settings: auto
    )
    XCTAssertEqual(
      party.actor?.side, .party
    )
    XCTAssertTrue(party.reacts)
    let foe = Fight(
      Fight.Stage.countering.battle,
      settings: never
    )
    foe.play(0)
    foe.endTurn()
    foe.endTurn()
    XCTAssertEqual(foe.actor?.side, .foes)
    XCTAssertFalse(foe.reacts)
    var ask = never
    ask.counters = .ask
    XCTAssertTrue(
      Fight(
        Fight.Stage.start.battle,
        settings: ask
      ).reacts
    )
  }
}

/// How often a test's wait ran, and the
/// log's length after its Next.
@MainActor
private final class Waits {
  var count = 0
  var after = 0
}
