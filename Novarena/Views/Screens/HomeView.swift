import SwiftUI

/// The first screen: the game's name, while
/// the arena is being built; a fight (three
/// a side at random), the picker and the
/// settings.
struct HomeView: View {
  /// Where settings are kept.
  let defaults: UserDefaults
  /// The fight Fight opened, if any.
  @State private var fight: Fight?

  init(defaults: UserDefaults) {
    self.defaults = defaults
  }

  var body: some View {
    VStack(spacing: 16) {
      Image(systemName: "bolt.fill")
        .font(.largeTitle)
        .foregroundStyle(.tint)
        .accessibilityHidden(true)
      Text("Novarena")
        .font(.largeTitle.bold())
      Text("""
        Heroes from every era are on \
        their way.
        """)
        .font(.title3)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .wrapsText()
      Button("Fight") {
        let made = Lineup.random().fight(
          Settings(defaults)
        )
        fight = made.onMatchup()
      }
      .buttonStyle(.gameMain)
      .padding(.top)
      .opens($fight)
      more
    }
    .padding()
    .fullWidth()
    .frame(maxHeight: .infinity)
    .background(Look.ground)
    .testID("home")
  }

  /// Choosing who fights, and the
  /// settings.
  private var more: some View {
    Group {
      NavigationLink("Choose who fights") {
        picker
      }
      NavigationLink(
        "Animation playground"
      ) {
        PlaygroundView()
      }
      NavigationLink("Settings") {
        SettingsView(defaults: defaults)
      }
    }
    .buttonStyle(.game)
  }

  /// Choosing who fights, three a side at
  /// random to start.
  private var picker: some View {
    PickerView(
      defaults: defaults,
      lineup: .random()
    )
  }
}
