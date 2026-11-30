import RuleSteward
import SwiftUI

/// The unit on turn's skills, a button
/// each (its numbers, then, with a target
/// in focus, what it would do to it from
/// the planned spot), under a line naming
/// that target.
/// Names come from the rules, so they carry
/// a `data-` identifier.
struct SkillList: View {
  let fight: Fight
  /// The unit on turn.
  let actor: BattleUnit

  init(fight: Fight, actor: BattleUnit) {
    self.fight = fight
    self.actor = actor
  }

  var body: some View {
    if let focus = fight.focus {
      let name = fight.battle.name(of: focus)
      Text("Against \(name)")
        .font(.caption)
        .foregroundStyle(.secondary)
        .testID("focus")
    }
    skills
  }

  /// What skill `index` would do to the
  /// target in focus, a line each.
  @ViewBuilder
  private func preview(
    _ index: Int
  ) -> some View {
    if let focus = fight.focus {
      ForEach(
        fight.preview(
          of: focus, with: index
        ),
        id: \.self
      ) {
        Text(verbatim: $0)
          .font(.caption.bold())
          .foregroundStyle(.tint)
      }
    }
  }

  /// One button per skill, with its power,
  /// cost, reach and weight; the picked
  /// one is checked.
  private var skills: some View {
    let all = actor.unit.abilities
    return ForEach(
      all.indices, id: \.self
    ) { index in
      Button {
        fight.choose(index)
      } label: {
        HStack {
          VStack(alignment: .leading) {
            details(all[index])
            preview(index)
          }
          Spacer()
          if fight.chosen == index {
            Image(systemName: "checkmark")
              .accessibilityHidden(true)
          }
        }
      }
      .disabled(!fight.battle.canUse(index))
      .testID("data-ability-\(index)")
    }
  }

  /// A skill's name, then its power, reach
  /// and weight, then its kind of damage
  /// and discipline (from the rules, so a
  /// `data-` identifier) and what it costs
  /// from which pools.
  private func details(
    _ ability: Ability
  ) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(verbatim: ability.name)
        .testID("data-ability-name")
      Group {
        numbers(ability)
        sources(ability)
      }
      .font(.caption)
      .foregroundStyle(.secondary)
    }
  }

  /// Its power, reach and weight, and
  /// whether it's a bonus.
  private func numbers(
    _ ability: Ability
  ) -> some View {
    HStack {
      Text("Power \(ability.power)")
      Text(ability.reachLabel)
      if let note = ability.weight.label {
        Text(note)
      }
      if ability.bonus != nil {
        Text("Bonus")
      }
    }
  }

  /// Its kind of damage and discipline,
  /// then what it costs from which pools.
  private func sources(
    _ ability: Ability
  ) -> some View {
    HStack {
      Text(verbatim: """
        \(ability.kind.name) · \
        \(ability.discipline.name)
        """)
        .testID("data-ability-kind")
      ForEach(
        ability.costLines, id: \.self
      ) {
        Text($0)
      }
    }
  }
}
