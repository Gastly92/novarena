import RuleSteward
import SwiftUI

/// The skills, at one height (0.0.54):
/// the level's name and the unit on
/// turn, the target picker, then the
/// skills (`SkillList`) in a list that
/// scrolls, or one skill's Info in its
/// place (`SkillDetail`), and at the
/// foot Back and Use, with why Use is
/// off. Back from Info comes back to
/// the list where it was scrolled to;
/// the skill, the target and the move
/// planned stay as they were. The unit
/// on turn's name comes from the rules,
/// so a `data-` identifier.
struct SkillsPanel: View {
  let fight: Fight
  /// The unit on turn.
  let actor: BattleUnit
  /// The skill at the top of the list as
  /// it's scrolled, kept while Info is
  /// open.
  @State private var top: Int?

  init(fight: Fight, actor: BattleUnit) {
    self.fight = fight
    self.actor = actor
    _top = State(initialValue: nil)
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      title
      TargetPicker(fight: fight)
      if let index = fight.skillInfo {
        SkillDetail(
          ability: skill(index),
          all: actor.unit.abilities,
          intensity: fight.battle.intensity
        )
      } else {
        list
      }
      PlanFooter(fight: fight)
    }
  }

  /// The unit on turn's skill `index`.
  private func skill(
    _ index: Int
  ) -> Ability {
    actor.unit.abilities[index]
  }

  /// The level's name and the unit on
  /// turn, in small grey text.
  private var title: some View {
    HStack {
      Text("Skills")
      Spacer()
      Text(verbatim: actor.unit.name)
        .testID("data-actor")
    }
    .font(.caption)
    .foregroundStyle(.secondary)
  }

  /// The skills, scrolling: as Info
  /// closes, the list comes back
  /// scrolled to the skill it showed at
  /// the top (`top`; none, at its top).
  private var list: some View {
    ScrollViewReader { reader in
      ScrollView {
        VStack(
          alignment: .leading, spacing: 8
        ) {
          SkillList(
            fight: fight, actor: actor
          )
        }
        .fullWidth(.leading)
        .scrollTargetLayout()
      }
      .scrollPosition(
        id: $top, anchor: .top
      )
      .onAppear {
        reader.scrollTo(top, anchor: .top)
      }
    }
  }
}

/// The foot of the skills: why Use is off
/// (or that the plan reaches), then Back
/// and the Use button, which stay put.
struct PlanFooter: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      reason
      HStack(alignment: .bottom) {
        Button(
          "Back", systemImage: "chevron.left"
        ) {
          fight.back()
        }
        .buttonStyle(.borderless)
        .testID("back")
        Spacer(minLength: 12)
        use
      }
    }
  }

  /// Whether the plan reaches, and if
  /// not, why; or what to pick first.
  @ViewBuilder
  private var reason: some View {
    if let says = fight.reachSays {
      Text(says)
        .font(.caption.bold())
        .foregroundStyle(
          fight.canUse ? Color.green : .red
        )
        .testID("reach")
    } else if let hint = fight.useHint {
      Text(hint)
        .font(.caption)
        .foregroundStyle(.secondary)
        .testID("use-hint")
    }
  }

  /// Use, naming the skill and its target
  /// once planned; off until it reaches.
  private var use: some View {
    Button {
      fight.use()
    } label: {
      if let title = fight.useTitle {
        Text(title)
      } else {
        Text("Use")
      }
    }
    .buttonStyle(.gameMain)
    .disabled(!fight.canUse)
    .testID("use-skill")
  }
}
