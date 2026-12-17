import RuleSteward
import SwiftUI

/// The unit on turn's skills, a button
/// each (its numbers, then what it would
/// do to its target from the planned
/// spot), under a line naming the target
/// in focus and why (`focusSays`).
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

  /// What skill `index` would do to its
  /// target (`Fight.skillPreview`), a
  /// line each.
  private func preview(
    _ index: Int
  ) -> some View {
    ForEach(
      fight.skillPreview(index),
      id: \.self
    ) {
      Text(verbatim: $0)
        .font(.caption.bold())
        .foregroundStyle(.tint)
    }
  }

  /// One button per skill, with its
  /// cost, reach and weight, an info
  /// button beside it; the picked one is
  /// checked.
  private var skills: some View {
    let all = actor.unit.abilities
    return ForEach(
      all.indices, id: \.self
    ) { index in
      HStack(alignment: .top) {
        skill(index, all[index])
        info(index)
      }
      if fight.skillInfo == index {
        lines(all[index])
      }
    }
  }

  /// Skill `index`'s button.
  private func skill(
    _ index: Int,
    _ ability: Ability
  ) -> some View {
    Button {
      fight.choose(index)
    } label: {
      HStack {
        VStack(alignment: .leading) {
          details(ability)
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

  /// The button that shows or hides skill
  /// `index`'s info (`lines`).
  private func info(
    _ index: Int
  ) -> some View {
    let open = fight.skillInfo == index
    return Button {
      fight.skillInfo = open ? nil : index
    } label: {
      Image(
        systemName: open
          ? "info.circle.fill"
          : "info.circle"
      )
      .accessibilityLabel("Skill info")
    }
    .buttonStyle(.borderless)
    .testID("skill-info-\(index)")
  }

  /// How its kind meets each layer, and
  /// what facing does (`kindLines`).
  private func lines(
    _ ability: Ability
  ) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      ForEach(
        ability.kindLines, id: \.self
      ) {
        Text($0)
      }
    }
    .font(.caption)
    .foregroundStyle(.secondary)
    .testID("skill-info")
  }

  /// A skill's name, then its
  /// reach and weight, then its kind of
  /// damage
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
