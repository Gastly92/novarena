import RuleSteward
import XCTest

/// Every unit in every team of one to
/// three (a unit can appear more than
/// once), each team against every other of
/// its size, both ways round, with plain
/// choices on both sides, in the open
/// arena, among the pillars, in the fen
/// and on the ramparts. No unit
/// should be good or bad: each should win
/// about half the battles it's in, at
/// every size, in each. Slow in a debug
/// build: CI runs it optimised, an arena
/// a job (`.github/scripts/balance.sh`).
final class BalanceTests: XCTestCase {
  /// Each unit's share of wins, in
  /// percent, over every battle of teams
  /// of `size` in `arena`; every battle
  /// has a winner.
  private func rates(
    _ size: Int,
    in arena: Arena
  ) -> [Int] {
    var simulator = Simulator(
      units: Unit.all
    )
    simulator.arena = arena
    let result = simulator.run(size: size)
    XCTAssertEqual(result.undecided, 0)
    return result.rates
  }

  /// Where they fight: the arena
  /// `BALANCE_ARENA` names (CI runs one a
  /// job, side by side), else all of them
  /// in name order.
  private var arenas: [Arena] {
    let all = Simulator.arenas
    let name = ProcessInfo.processInfo
      .environment["BALANCE_ARENA"]
    if let name, let arena = all[name] {
      return [arena]
    }
    return all.keys.sorted().compactMap {
      all[$0]
    }
  }

  /// One on one: each wins 33% to 66% of
  /// its fights.
  func testOneOnOne() {
    for arena in arenas {
      for rate in rates(1, in: arena) {
        XCTAssertTrue(
          (33...66).contains(rate)
        )
      }
    }
  }

  /// In teams of two and three, each wins
  /// 40% to 60% of the battles it's in.
  func testTeams() {
    for arena in arenas {
      for size in 2...3 {
        for rate in rates(size, in: arena) {
          XCTAssertTrue(
            (40...60).contains(rate)
          )
        }
      }
    }
  }

  /// The other side can win too.
  func testTheFoesCanWin() {
    var battle = Battle(
      party: [.gerald],
      foes: [.oswin]
    )
    battle.playPlainly(turns: 600)
    XCTAssertEqual(
      battle.log.last?.description,
      "The foes win"
    )
  }
}
