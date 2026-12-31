import RuleSteward
import SwiftUI

/// A unit's card, opened from the arena (a
/// long press), its portrait or Unit
/// info: its row (`UnitRow`), with what
/// the picked skill would do to it.
/// Opened over the battle (`GameSheet`).
struct UnitCardView: View {
  let fight: Fight
  /// The unit shown.
  let id: Int
  /// Closes it.
  let close: @MainActor () -> Void

  init(
    fight: Fight,
    id: Int,
    close: @escaping @MainActor () -> Void
  ) {
    self.fight = fight
    self.id = id
    self.close = close
  }

  var body: some View {
    GameSheet("Unit", close: close) {
      let unit = fight.battle.units[id]
      if let sheet = unit.sheet {
        UnitArt(
          sheet: sheet,
          size: 96,
          shield: true
        )
          .frame(maxWidth: .infinity)
          .accessibilityHidden(true)
      }
      UnitRow(
        unit: unit,
        intensity: fight.battle.intensity,
        preview: fight.preview(of: id)
      )
    }
  }
}
