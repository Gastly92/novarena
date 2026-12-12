import RuleSteward
import SwiftUI

/// Planning a move (dragged or tapped in
/// the arena): Commit move, the main
/// thing to do, and Undo; then how far it
/// goes and what's left; then, with a
/// unit picked, ways to walk toward it.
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
  /// rules, so a `data-` identifier):
  /// Walk toward it, up close, or get it
  /// in reach of one of the skills that
  /// can be used on it.
  private func toward(
    _ unit: BattleUnit
  ) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Text(verbatim: unit.unit.name)
          .font(.headline)
          .testID("data-approached")
        Spacer()
        Button("Walk toward") {
          fight.upClose()
        }
        .disabled(
          !fight.changes(to: fight.closeSpot)
        )
        .testID("up-close")
      }
      if !fight.reachSkills.isEmpty {
        Text("Get in reach of")
          .font(.caption)
          .foregroundStyle(.secondary)
        Flow { reach }
      }
    }
    .buttonStyle(.game)
  }

  /// A button for each skill that can be
  /// used on the unit picked, walking to
  /// the edge of its reach; off if it
  /// can't get there this turn, or is
  /// there.
  private var reach: some View {
    let skills = fight.actor?.unit.abilities
      ?? []
    return ForEach(
      fight.reachSkills, id: \.self
    ) { index in
      Button {
        fight.inRange(with: index)
      } label: {
        Text(verbatim: skills[index].name)
      }
      .disabled(
        !fight.changes(
          to: fight.rangeSpot(index)
        )
      )
      .testID("data-reach-\(index)")
    }
  }
}
