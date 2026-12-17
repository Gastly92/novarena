import RuleSteward
import SwiftUI

/// The unit on turn's skills, a button
/// each (its numbers, then what it would
/// do to its target from the planned
/// spot) with its Info beside it, under a
/// line naming the target in focus and
/// why (`focusSays`); under the skill
/// planned, Get in reach (walking just
/// into it), Back away (to the edge of
/// its reach) and Cancel. Each row is
/// known by its skill's index, so the
/// list can come back to it. Names come
/// from the rules, so they carry a
/// `data-` identifier.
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

  /// What skill `index` would do
  /// (`Fight.rowPreview`), a line each.
  private func preview(
    _ index: Int
  ) -> some View {
    ForEach(
      fight.rowPreview(index),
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
  /// checked, the planned one has its
  /// plan's buttons under it.
  private var skills: some View {
    let all = actor.unit.abilities
    return ForEach(
      all.indices, id: \.self
    ) { index in
      VStack(alignment: .leading) {
        HStack(alignment: .top) {
          skill(index, all[index])
          info(index)
        }
        if fight.aimed?.ability == index {
          tools
        }
      }
      .id(index)
    }
  }

  /// The plan's buttons: Get in reach,
  /// Back away, and Cancel.
  private var tools: some View {
    HStack(spacing: 16) {
      Button("Get in reach") {
        fight.getInReach()
      }
      .disabled(!fight.canGetInReach)
      .testID("get-in-reach")
      Button("Back away") {
        fight.backAway()
      }
      .disabled(!fight.canBackAway)
      .testID("back-away")
      Spacer()
      Button("Cancel", role: .cancel) {
        fight.cancel()
      }
    }
    .buttonStyle(.borderless)
    .font(.caption)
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

  /// The button that opens skill
  /// `index`'s Info, in place of the
  /// list (`SkillDetail`).
  private func info(
    _ index: Int
  ) -> some View {
    Button {
      fight.readInfo(index)
    } label: {
      Image(systemName: "info.circle")
        .accessibilityLabel("Skill info")
    }
    .buttonStyle(.borderless)
    .testID("skill-info-\(index)")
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
