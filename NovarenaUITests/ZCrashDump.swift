import XCTest

/// Temporary: prints the app's crash
/// reports from the host Mac into the log,
/// to find why testMovesAndEndsTheTurn
/// crashes the app. Runs last.
final class ZCrashDump: XCTestCase {
  /// The steps that crash, eight times.
  @MainActor
  func testARepeats() {
    for _ in 0..<8 {
      let app = App.show(.battle)
      app.buttons["move"].tap()
      app.spot(x: 450, y: 200).tap()
      app.buttons["Commit move"].tap()
      app.buttons["Wait"].tap()
      XCTAssertTrue(
        app.buttons["Next"].appears()
      )
    }
  }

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
      for line in lines.prefix(300) {
        XCTFail("CRASHDUMP \(name) \(line)")
      }
    }
  }
}
