@testable import Novarena
import XCTest

@MainActor
final class FightSpeedTests: XCTestCase {
  func testSpeeds() {
    let all = Settings.Speed.allCases
    XCTAssertEqual(Settings().speed, .fast)
    XCTAssertEqual(
      all.map(\.next),
      [.medium, .fast, .slow]
    )
    let gaps = all.map(\.gap)
    XCTAssertEqual(gaps, [2.2, 1.3, 0.2])
    XCTAssertEqual(
      gaps, gaps.sorted(by: >)
    )
    XCTAssertEqual(
      Set(all.map(\.title)).count, 3
    )
  }

  /// A speed picked is kept where the
  /// settings came from, and read back.
  func testKeeps() {
    let defaults = AppLaunch.clean(
      "speed.test"
    )
    defaults.set(
      "veryFast", forKey: Settings.speedKey
    )
    var settings = Settings(defaults)
    XCTAssertEqual(settings.speed, .fast)
    settings.keep(.slow)
    XCTAssertEqual(settings.speed, .slow)
    XCTAssertEqual(
      Settings(defaults).speed, .slow
    )
  }

  func testFaster() {
    let fight = Fight(stage: .watching)
    XCTAssertTrue(fight.motion.fast)
    let fast = fight.pause(at: 0)
    fight.faster()
    XCTAssertFalse(fight.motion.fast)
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
      fight.playback, .slow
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
}

/// How often a test's wait ran, and
/// for how long each time.
@MainActor
private final class Steps {
  var count = 0
  var pauses: [Double] = []
}
