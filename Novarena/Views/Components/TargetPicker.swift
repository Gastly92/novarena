import SwiftUI

/// The target picker on the turn card,
/// with the skills or the move open
/// (D1d): arrows either side step
/// through the other units, nearest first
/// (`Fight.step`), with the unit picked's
/// name between them, which opens its
/// card; or "No target". On the card, as
/// picking a target is part of choosing
/// a skill or a walk (from 0.0.41; it was
/// in the top bar). The name comes from
/// the rules, so a `data-` identifier.
struct TargetPicker: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    HStack(spacing: 6) {
      arrow(
        "Previous target",
        "chevron.left",
        by: -1
      )
      .testID("target-back")
      picked
        .fullWidth()
      arrow(
        "Next target",
        "chevron.right",
        by: 1
      )
      .testID("target-next")
    }
  }

  /// The unit picked, a button opening
  /// its card; or "No target".
  @ViewBuilder
  private var picked: some View {
    if let unit = fight.picked {
      Button {
        fight.openCard()
      } label: {
        Text(verbatim: unit.unit.name)
          .lineLimit(1)
      }
      .foregroundStyle(unit.side.color)
      .testID("data-picked")
    } else {
      Text("No target")
        .font(.caption)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .testID("no-target")
    }
  }

  /// A round arrow, named `title` for
  /// VoiceOver, stepping `step` targets.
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
