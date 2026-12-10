import SwiftUI

/// Asks before leaving a battle still
/// being fought (from 0.0.40: Leave
/// quit at once, mid fight): a panel in
/// the middle of the screen, the battle
/// dimmed behind it, with Stay, the main
/// thing to do, and Leave.
struct LeavePanel: View {
  /// Closes the panel, back to the fight.
  let stay: @MainActor () -> Void
  @Environment(\.dismiss)
  private var dismiss

  init(
    stay: @escaping @MainActor () -> Void
  ) {
    self.stay = stay
  }

  var body: some View {
    VStack(
      alignment: .leading, spacing: 12
    ) {
      Text("Leave the battle?")
        .font(.headline)
        .accessibilityAddTraits(.isHeader)
        .testID("leave-title")
      Text("It ends here, and isn't saved.")
        .font(.subheadline)
        .foregroundStyle(.secondary)
      HStack(spacing: 12) {
        Button("Stay", action: stay)
          .buttonStyle(.gameMain)
          .testID("stay")
        Button("Leave") {
          dismiss()
        }
        .buttonStyle(.game)
        .testID("confirm-leave")
      }
    }
    .panel()
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(.isModal)
    .padding(24)
    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity
    )
    .background(Look.ground.opacity(0.7))
  }
}
