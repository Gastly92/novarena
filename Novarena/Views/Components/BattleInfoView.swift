import RuleSteward
import SwiftUI

/// About the battle as a whole: the round,
/// how hard hits land, and what the
/// arena's ground does. Opened over the
/// battle (`GameSheet`).
struct BattleInfoView: View {
  let battle: Battle
  /// Closes it.
  let close: @MainActor () -> Void

  init(
    battle: Battle,
    close: @escaping @MainActor () -> Void
  ) {
    self.battle = battle
    self.close = close
  }

  var body: some View {
    GameSheet("Battle info", close: close) {
      LabeledContent(
        "Round",
        value: battle.round,
        format: .number
      )
      LabeledContent(
        "Intensity",
        value: battle.intensity.says
      )
      Text("""
        All damage is scaled by this; \
        healing isn't. It rises each \
        round, so fights always end. \
        Burn numbers already count it.
        """)
        .font(.footnote)
        .foregroundStyle(.secondary)
        .wrapsText()
      if !kinds.isEmpty {
        Text("Ground")
          .font(.headline)
          .accessibilityAddTraits(.isHeader)
        ForEach(kinds, id: \.name) {
          ground($0)
        }
      }
    }
  }

  /// One of each kind of ground, by name.
  private var kinds: [Ground] {
    Ground.kinds(in: battle.arena)
  }

  /// A kind of ground: its name and what
  /// it does.
  private func ground(
    _ ground: Ground
  ) -> some View {
    VStack(alignment: .leading) {
      Text(verbatim: ground.name)
        .testID("data-ground")
      ForEach(
        ground.says(at: battle.intensity),
        id: \.self
      ) {
        Text($0)
          .font(.footnote)
          .foregroundStyle(.secondary)
          .wrapsText()
      }
    }
  }
}
