import RuleSteward
import SwiftUI

/// About the battle as a whole: the round,
/// how hard hits land, and what the
/// arena's ground does. Shown as a sheet
/// from the battle.
struct BattleInfoView: View {
  let battle: Battle
  @Environment(\.dismiss)
  private var dismiss

  init(battle: Battle) {
    self.battle = battle
  }

  var body: some View {
    List {
      Section {
        LabeledContent(
          "Round",
          value: battle.round,
          format: .number
        )
        LabeledContent(
          "Intensity",
          value: battle.intensity,
          format: .percent
        )
      } footer: {
        Text("""
          Every hit does this share of \
          its damage. It starts low and \
          rises a little each round, so \
          fights always end.
          """)
      }
      if !kinds.isEmpty {
        Section("Ground") {
          ForEach(kinds, id: \.name) {
            ground($0)
          }
        }
      }
    }
    .navigationTitle("Battle info")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      Button("Done") {
        dismiss()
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
      Text(ground.footing.says)
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
  }
}
