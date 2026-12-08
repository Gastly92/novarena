import SwiftUI

/// The battle's log, newest first. Lines
/// come from the rules, so they carry a
/// `data-` identifier. Opened over the
/// battle (`GameSheet`).
struct LogView: View {
  let fight: Fight
  /// Closes it.
  let close: @MainActor () -> Void

  init(
    fight: Fight,
    close: @escaping @MainActor () -> Void
  ) {
    self.fight = fight
    self.close = close
  }

  var body: some View {
    GameSheet("Log", close: close) {
      ForEach(
        Array(fight.latest.enumerated()),
        id: \.offset
      ) {
        Text(verbatim: $0.element)
          .font(.caption.monospaced())
          .wrapsText()
          .testID("data-log")
      }
    }
  }
}
