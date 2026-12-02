import Foundation
import RuleSteward
import XCTest

/// A shard of the balance run, for CI: the
/// arena `BALANCE_ARENA` names, the battles
/// of shard `BALANCE_SHARD` ("1/4": the
/// second of four), at every team size,
/// written as JSON to `BALANCE_OUT` for
/// `.github/scripts/balance-check.py` to
/// add up and check against the bounds
/// `BalanceTests` holds a whole run to.
/// Skipped without `BALANCE_OUT`.
final class BalanceShardTests: XCTestCase {
  private let env = ProcessInfo.processInfo
    .environment

  /// What a shard found at one team size.
  private struct Counts: Encodable {
    let size: Int
    let wins: [Int]
    let fought: [Int]
  }

  /// What a shard writes.
  private struct Shard: Encodable {
    let arena: String
    let names: [String]
    let sizes: [Counts]
  }

  func testShard() throws {
    guard let out = env["BALANCE_OUT"],
      let name = env["BALANCE_ARENA"],
      let arena = Simulator.arenas[name]
    else {
      throw XCTSkip("BALANCE_OUT is not set")
    }
    let parts = (env["BALANCE_SHARD"]
      ?? "0/1").split(separator: "/")
      .compactMap { Int($0) }
    let shard = (parts[0], parts[1])
    var simulator = Simulator(
      units: Unit.all
    )
    simulator.arena = arena
    let sizes = (1...3).map { size in
      let result = simulator.run(
        size: size, shard: shard
      )
      XCTAssertEqual(result.undecided, 0)
      return Counts(
        size: size,
        wins: result.wins,
        fought: result.fought
      )
    }
    let data = try JSONEncoder().encode(
      Shard(
        arena: name,
        names: Unit.all.map(\.name),
        sizes: sizes
      )
    )
    try data.write(
      to: URL(fileURLWithPath: out)
    )
  }
}
