import XCTest

/// Temporary: prints the app's crash
/// reports from the host Mac into the log,
/// to find why testMovesAndEndsTheTurn
/// crashes the app. Runs last.
final class ZCrashDump: XCTestCase {
  func testDumpsCrashes() throws {
    let env = ProcessInfo.processInfo
      .environment
    let home = try XCTUnwrap(
      env["SIMULATOR_HOST_HOME"]
    )
    let dir = URL(fileURLWithPath: home)
      .appending(path: "Library/Logs")
      .appending(path: "DiagnosticReports")
    let all = try FileManager.default
      .contentsOfDirectory(atPath: dir.path)
    print("CRASHDUMP files: \(all)")
    for name in all
    where name.contains("Novarena") {
      let file = dir.appending(path: name)
      let text = try String(
        contentsOf: file, encoding: .utf8
      )
      let keys = [
        "symbol", "exception", "signal",
        "termination", "asi", "Fatal",
        "reason", "faulting", "indicator",
        "captureTime",
      ]
      let lines = text.split(separator: "\n")
        .filter { line in
          keys.contains { line.contains($0) }
        }
      print("CRASHDUMP file \(name)")
      for line in lines.prefix(300) {
        print("CRASHDUMP \(line)")
      }
    }
  }
}
