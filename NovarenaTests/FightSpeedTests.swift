@testable import Novarena
import XCTest

/// Auto battle's speed (from 0.0.57's
/// notes): slow, medium, fast or very
/// fast, kept for later fights.
@MainActor
final class FightSpeedTests: XCTestCase {
  /// Fast by default; the button goes
  /// round them all; each pauses less
  /// than the one before; very fast
  /// plays the motion twice as fast too;
  /// each has its own name.
  func testSpeeds() {
    let all = Settings.Speed.allCases
    XCTAssertEqual(Settings().speed, .fast)
    XCTAssertEqual(
      all.map(\.next),
      [.medium, .fast, .veryFast, .slow]
    )
    let gaps = all.map(\.gap)
    XCTAssertEqual(
      gaps, gaps.sorted(by: >)
    )
    XCTAssertEqual(
      all.map(\.pace), [1, 1, 1, 2]
    )
    XCTAssertEqual(
      Set(all.map(\.title)).count, 4
    )
  }

  /// A speed picked is kept where the
  /// settings came from, and read back.
  func testKeeps() {
    let defaults = AppLaunch.clean(
      "speed.test"
    )
    var settings = Settings(defaults)
    settings.keep(.slow)
    XCTAssertEqual(settings.speed, .slow)
    XCTAssertEqual(
      Settings(defaults).speed, .slow
    )
  }

  /// Each tap of the button moves on a
  /// speed: from fast to very fast,
  /// which pauses less, then round to
  /// slow, which pauses longest.
  func testFaster() {
    let fight = Fight(stage: .watching)
    let fast = fight.pause(at: 0)
    fight.faster()
    XCTAssertEqual(
      fight.settings.speed, .veryFast
    )
    XCTAssertLessThan(
      fight.pause(at: 0), fast
    )
    fight.faster()
    XCTAssertEqual(
      fight.settings.speed, .slow
    )
    XCTAssertGreaterThan(
      fight.pause(at: 0), fast
    )
  }

  /// A speed picked during a wait changes
  /// what the screen plays at, which cuts
  /// that wait short with no step taken
  /// (the sleep cancelled says stop); the
  /// fresh playing waits from then at the
  /// new speed, then steps (Dot's
  /// review). Paused, nothing plays.
  func testChangesMidWait() async {
    let fight = Fight(stage: .watching)
    XCTAssertEqual(fight.playback, .fast)
    let start = fight.battle.log.count
    await fight.playOn(
      now: { 0 },
      wait: { _ in
        await MainActor.run {
          fight.faster()
          return false
        }
      }
    )
    XCTAssertEqual(
      fight.battle.log.count, start
    )
    XCTAssertEqual(
      fight.playback, .veryFast
    )
    let steps = Steps()
    await fight.playOn(
      now: { 0 },
      wait: { pause in
        await MainActor.run {
          steps.count += 1
          steps.pauses.append(pause)
          return steps.count == 1
        }
      }
    )
    XCTAssertEqual(steps.pauses.count, 2)
    XCTAssertGreaterThan(
      fight.battle.log.count, start
    )
    fight.paused = true
    XCTAssertNil(fight.playback)
  }

  /// Very fast, the turns play on with
  /// their motion queued at twice the
  /// pace, which goes back to the usual
  /// for steps taken by hand.
  func testVeryFast() async {
    let fight = Fight(stage: .watching)
    fight.settings.speed = .veryFast
    let start = fight.battle.log.count
    let steps = Steps()
    await fight.playOn(
      now: { 0 },
      wait: { _ in
        await MainActor.run {
          steps.count += 1
          return steps.count < 4
        }
      }
    )
    XCTAssertGreaterThan(
      fight.battle.log.count, start
    )
    XCTAssertEqual(fight.motion.pace, 1)
  }
}

/// How often a test's wait ran, and
/// for how long each time.
@MainActor
private final class Steps {
  var count = 0
  var pauses: [Double] = []
}
