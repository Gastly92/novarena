import RuleSteward
import SwiftUI

/// The unit on turn's skills, a button
/// each (its strength and numbers, then,
/// with a target
/// in focus, what it would do to it from
/// the planned spot), under a line naming
/// that target and why (`focusSays`).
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
    if let says = fight.focusSays {
      Text(says)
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

  /// One button per skill, with its
  /// strength, cost, reach and weight;
  /// the picked one is checked.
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

  /// A skill's name and strength, then its
  /// reach and weight, then its kind of
  /// damage
  /// and discipline (from the rules, so a
  /// `data-` identifier) and what it costs
  /// from which pools.
  private func details(
    _ ability: Ability
  ) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      HStack {
        Text(verbatim: ability.name)
          .testID("data-ability-name")
        strength(ability)
      }
      Group {
        numbers(ability)
        sources(ability)
      }
      .font(.caption)
      .foregroundStyle(.secondary)
    }
  }

  /// How strong it is beside the unit's
  /// other skills (`Ability.strength`),
  /// as three dots, that many filled.
  private func strength(
    _ ability: Ability
  ) -> some View {
    let level = ability.strength(
      among: actor.unit.abilities
    )
    return HStack(spacing: 2) {
      ForEach(1...3, id: \.self) {
        Image(
          systemName: $0 <= level
            ? "circle.fill" : "circle"
        )
      }
    }
    .imageScale(.small)
    .foregroundStyle(.orange)
    .accessibilityElement()
    .accessibilityLabel(
      "Strength \(level) of 3"
    )
  }

  /// Its reach and weight, and whether
  /// it's a bonus.
  private func numbers(
    _ ability: Ability
  ) -> some View {
    HStack {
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
