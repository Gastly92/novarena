import RuleSteward
import SwiftUI

/// The battle's log, newest first. Lines
/// come from the rules, so they carry a
/// `data-` identifier. Shown as a sheet
/// from the battle.
struct LogView: View {
  let fight: Fight
  @Environment(\.dismiss)
  private var dismiss

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    List {
      ForEach(
        Array(fight.latest.enumerated()),
        id: \.offset
      ) {
        Text(verbatim: $0.element)
          .font(.caption.monospaced())
          .testID("data-log")
      }
    }
    .navigationTitle("Log")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      Button("Done") {
        dismiss()
      }
    }
  }
}
