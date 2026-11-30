import RuleSteward
import SwiftUI

/// The planned skill's target, under its
/// Use button: a unit's row (its layers,
/// and what the skill would do), or for a
/// wall, what it would do to it.
/// Lines come from the rules, so they carry
/// a `data-` identifier.
struct TargetRow: View {
  let fight: Fight
  /// The target id.
  let target: Int

  init(fight: Fight, target: Int) {
    self.fight = fight
    self.target = target
  }

  var body: some View {
    if fight.battle.wall(of: target) != nil {
      ForEach(
        fight.preview(of: target),
        id: \.self
      ) {
        Text(verbatim: $0)
          .font(.caption)
          .foregroundStyle(.secondary)
          .testID("data-wall-preview")
      }
    } else {
      UnitRow(
        unit: fight.battle.units[target],
        preview: fight.preview(of: target)
      )
    }
  }
}
