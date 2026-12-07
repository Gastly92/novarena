import RuleSteward
import SwiftUI

/// A party unit's turn on the turn card,
/// a short tree (`Fight.level`): its
/// portrait and layers beside Move,
/// Skills, Wait and Status; Skills opens
/// the plan and the skills, Move the
/// move, each with Back. Names come
/// from the rules, so a `data-`
/// identifier.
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
      switch fight.level {
      case .commands:
        HStack(alignment: .top) {
          strip
          Spacer()
          commands
        }
      case .skills:
        back("Skills")
        PlanPanel(fight: fight)
        SkillList(fight: fight, actor: actor)
      case .move:
        back("Move")
        MovePanel(fight: fight)
      }
    }
  }

  /// The unit on turn: its initial, name
  /// and a bar per layer.
  private var strip: some View {
    HStack(alignment: .top) {
      Initial(unit: actor)
      VStack(
        alignment: .leading, spacing: 4
      ) {
        Text(verbatim: actor.unit.name)
          .font(.headline)
          .testID("data-actor")
        bars
      }
      .frame(maxWidth: 160)
    }
  }

  /// A bar per layer, outermost first,
  /// saying what's left of it.
  private var bars: some View {
    ForEach(
      Array(actor.unit.layers.enumerated()),
      id: \.offset
    ) {
      let left = actor.layers[$0.offset]
      ProgressView(
        value: Double(left),
        total: Double($0.element.points)
      )
      .accessibilityLabel(
        Text(actor.says(
          $0.offset, left: left
        ))
      )
    }
  }

  /// Move, Skills, Wait and Status, one
  /// over the other.
  private var commands: some View {
    VStack(
      alignment: .leading, spacing: 10
    ) {
      Button(
        "Move", systemImage: "figure.walk"
      ) {
        fight.moving = true
      }
      .testID("move")
      Button(
        "Skills", systemImage: "sparkles"
      ) {
        fight.showsSkills = true
      }
      .testID("skills")
      Button(
        "Wait", systemImage: "hourglass"
      ) {
        fight.endTurn()
      }
      Button(
        "Status",
        systemImage: "person.text.rectangle"
      ) {
        fight.status()
      }
      .testID("status")
    }
    .buttonStyle(.borderless)
  }

  /// Back up a level, and the level's
  /// name (`title`) and the unit on turn.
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
      Text(title)
        .font(.headline)
      Text(verbatim: actor.unit.name)
        .foregroundStyle(.secondary)
        .testID("data-actor")
    }
  }
}
