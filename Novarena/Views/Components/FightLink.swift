import SwiftUI

extension View {
  /// Opens `fight` on its matchup once
  /// it's set, and clears it on the way
  /// back. Set it as Fight is tapped, so
  /// it starts with the settings as they
  /// are then (0.0.59's notes: a speed
  /// picked in Settings didn't reach
  /// the next fight, which a link had
  /// built as the screen first showed).
  func opens(
    _ fight: Binding<Fight?>
  ) -> some View {
    let open = Binding(
      get: { fight.wrappedValue != nil },
      set: { _ in fight.wrappedValue = nil }
    )
    return navigationDestination(
      isPresented: open
    ) {
      if let shown = fight.wrappedValue {
        BattleView(
          fight: shown, shown: .matchup
        )
      }
    }
  }
}
