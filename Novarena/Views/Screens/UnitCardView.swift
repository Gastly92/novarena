import RuleSteward
import SwiftUI

/// A unit's card, opened from the arena (a
/// long press), its portrait or Unit
/// info: its row (`UnitRow`), with what
/// the picked skill would do to it.
/// Shown as a sheet from the battle.
struct UnitCardView: View {
  let fight: Fight
  /// The unit shown.
  let id: Int
  @Environment(\.dismiss)
  private var dismiss

  init(fight: Fight, id: Int) {
    self.fight = fight
    self.id = id
  }

  var body: some View {
    List {
      UnitRow(
        unit: fight.battle.units[id],
        preview: fight.preview(of: id)
      )
    }
    .navigationTitle("Unit")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      Button("Done") {
        dismiss()
      }
    }
  }
}
