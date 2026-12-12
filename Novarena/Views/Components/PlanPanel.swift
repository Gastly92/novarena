import RuleSteward
import SwiftUI

/// The planned skill and its target: a
/// button to use it (off while it
/// doesn't reach), a line saying whether
/// it reaches and, when it does, what it
/// would do, then Get in reach (walking
/// just into it), Back away (to the edge
/// of its reach) and Cancel side by side.
/// Names come from the rules, in a
/// sentence to translate.
struct PlanPanel: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    if let aimed = fight.aimed,
      let title = fight.useTitle {
      VStack(
        alignment: .leading, spacing: 8
      ) {
        Button(title) {
          fight.use()
        }
        .buttonStyle(.gameMain)
        .disabled(!fight.canUse)
        .testID("use-skill")
        outcome(aimed.target)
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
      }
    }
  }

  /// Whether the plan reaches `target`
  /// and, if so (or if nothing says,
  /// e.g. out of sight), what it would
  /// do: on one line when it fits, else
  /// a line each.
  private func outcome(
    _ target: Int
  ) -> some View {
    ViewThatFits(in: .horizontal) {
      HStack { said(target) }
      VStack(
        alignment: .leading, spacing: 2
      ) {
        said(target)
      }
    }
    .font(.caption.bold())
  }

  /// What `outcome` says, a view each.
  @ViewBuilder
  private func said(
    _ target: Int
  ) -> some View {
    if let says = fight.reachSays {
      Text(says)
        .foregroundStyle(
          fight.canUse ? Color.green : .red
        )
        .testID("reach")
    }
    if fight.canUse
      || fight.reachSays == nil {
      effects(target)
    }
  }

  /// What the plan would do to `target`, a
  /// line each: a wall's from the rules,
  /// so a `data-` identifier.
  @ViewBuilder
  private func effects(
    _ target: Int
  ) -> some View {
    let lines = fight.preview(of: target)
    if fight.battle.wall(of: target) != nil {
      ForEach(lines, id: \.self) {
        Text(verbatim: $0)
          .testID("data-wall-preview")
      }
    } else {
      ForEach(lines, id: \.self) {
        Text($0)
          .foregroundStyle(.tint)
      }
    }
  }
}
