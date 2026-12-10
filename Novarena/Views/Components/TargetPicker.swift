import SwiftUI

/// The target picker over the arena on a
/// party unit's turn (D1d): arrows either
/// side step through the other units,
/// nearest first (`Fight.step`), with the
/// unit picked between them, and Info for
/// its card (`PickedRow`).
struct TargetPicker: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    HStack(spacing: 8) {
      arrow(
        "Previous target",
        "chevron.left",
        by: -1
      )
      .testID("target-back")
      if let unit = fight.picked {
        PickedRow(fight: fight, unit: unit)
      } else {
        Text("No target")
          .font(.caption)
          .foregroundStyle(.secondary)
          .testID("no-target")
      }
      arrow(
        "Next target",
        "chevron.right",
        by: 1
      )
      .testID("target-next")
    }
  }

  /// A round arrow, named `title` for
  /// VoiceOver, stepping `by` targets.
  private func arrow(
    _ title: LocalizedStringKey,
    _ image: String,
    by step: Int
  ) -> some View {
    Button(title, systemImage: image) {
      fight.step(step)
    }
    .labelStyle(.iconOnly)
    .buttonStyle(.gameRound)
  }
}
