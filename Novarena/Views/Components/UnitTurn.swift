import RuleSteward
import SwiftUI

/// A level below a party unit's commands
/// (`Fight.level`), with Back and the
/// target picker: the plan and the
/// skills, or the move; or Wait, which
/// way to face as the turn ends. The unit
/// on turn's name comes from the rules,
/// so a `data-` identifier.
struct UnitTurn: View {
  let fight: Fight
  /// The unit on turn.
  let actor: BattleUnit

  init(fight: Fight, actor: BattleUnit) {
    self.fight = fight
    self.actor = actor
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      if fight.level == .face {
        back("Wait")
        face
      } else if fight.level == .move {
        back("Planning a move")
        TargetPicker(fight: fight)
        MovePanel(fight: fight)
      } else {
        back("Skills")
        TargetPicker(fight: fight)
        PlanPanel(fight: fight)
        SkillList(fight: fight, actor: actor)
      }
    }
  }

  /// Which way to face as the turn ends
  /// (D4), then Wait again to end it.
  private var face: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("""
        Tap where to face, then Wait. With \
        no tap, it faces the nearest foe.
        """)
        .font(.caption)
        .foregroundStyle(.secondary)
      Button("Wait") {
        fight.endTurn()
      }
      .buttonStyle(.gameMain)
      .testID("face-wait")
    }
  }

  /// Back up a level, and the level's
  /// name (`title`) and the unit on turn,
  /// in small grey text: from 0.0.40, a
  /// bold "Move" read as the button to
  /// press, rather than Commit move.
  private func back(
    _ title: LocalizedStringKey
  ) -> some View {
    HStack {
      Button(
        "Back", systemImage: "chevron.left"
      ) {
        fight.back()
      }
      .buttonStyle(.borderless)
      .testID("back")
      Spacer()
      Group {
        Text(title)
        Text(verbatim: actor.unit.name)
          .testID("data-actor")
      }
      .font(.caption)
      .foregroundStyle(.secondary)
    }
  }
}
