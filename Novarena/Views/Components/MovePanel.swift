import RuleSteward
import SwiftUI

/// Planning a move (dragged or tapped in
/// the arena): Commit move, the main
/// thing to do, and Undo; then how far it
/// goes and what's left; then, with a
/// unit picked, Walk toward it.
struct MovePanel: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(spacing: 12) {
        Button("Commit move") {
          fight.commit()
        }
        .buttonStyle(.gameMain)
        .testID("commit")
        Button("Undo") {
          fight.undo()
        }
        .buttonStyle(.game)
      }
      .disabled(fight.ghost == nil)
      Text(fight.moveStatus)
        .font(.caption)
        .foregroundStyle(.secondary)
        .testID("move-status")
      if let unit = fight.approached {
        toward(unit)
      }
    }
  }

  /// The unit picked (its name from the
  /// rules, so a `data-` identifier) and
  /// Walk toward it, up close.
  private func toward(
    _ unit: BattleUnit
  ) -> some View {
    HStack {
      Text(verbatim: unit.unit.name)
        .font(.headline)
        .testID("data-approached")
      Spacer()
      Button("Walk toward") {
        fight.upClose()
      }
      .buttonStyle(.game)
      .disabled(
        !fight.changes(to: fight.closeSpot)
      )
      .testID("up-close")
    }
  }
}
