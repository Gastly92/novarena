import SwiftUI

/// A panel opened over the battle (the
/// log, the battle's info, a unit's card),
/// in the game's look rather than an iOS
/// sheet: its title and Done along the
/// top, then what it holds, scrolling
/// once it's taller than the screen.
struct GameSheet<Content: View>: View {
  /// Named along the top.
  let title: LocalizedStringKey
  /// Closes it.
  let close: @MainActor () -> Void
  /// What it holds.
  let content: Content

  init(
    _ title: LocalizedStringKey,
    close: @escaping @MainActor () -> Void,
    @ViewBuilder content: () -> Content
  ) {
    self.title = title
    self.close = close
    self.content = content()
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Text(title)
          .font(.headline)
          .accessibilityAddTraits(.isHeader)
          .testID("sheet-title")
        Spacer()
        Button("Done", action: close)
          .buttonStyle(.game)
      }
      .padding(.bottom, 10)
      ViewThatFits(in: .vertical) {
        held
        ScrollView { held }
      }
    }
    .panel()
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(.isModal)
    .padding(12)
    .frame(
      maxHeight: .infinity, alignment: .top
    )
    .background(Look.ground.opacity(0.7))
  }

  /// What it holds, in a column.
  private var held: some View {
    VStack(
      alignment: .leading, spacing: 12
    ) {
      content
    }
    .fullWidth(.leading)
  }
}
