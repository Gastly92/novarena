import RuleSteward
import SwiftUI

/// The turn's panels at the foot of the
/// battle, over the arena. With a party
/// unit's commands up, two small ones in
/// the corners: the unit (`UnitPanel`)
/// bottom left, its commands
/// (`CommandMenu`) bottom right, the
/// middle left clear. Otherwise one panel
/// across the foot, only as high as it
/// needs up to `most`, then scrolling: a
/// level below the commands
/// (`UnitTurn`), the commander's turn, a
/// foe's, or the outcome once the battle
/// is over, with Fight again and Leave
/// (from 0.0.45: back to the title, or
/// to the picker if opened from there).
/// The skills keep one height, `tall`
/// (it grows with the text size) up to
/// `most`, and scroll inside (0.0.54);
/// so does the commander's turn (0.0.55).
struct TurnCard: View {
  let fight: Fight
  /// The most the panel across the foot
  /// may take up, in points.
  let most: Double
  /// Told where the panels' top edge is
  /// on the screen, as it changes.
  let edge: EdgeReport
  /// Leaves the battle, once it's over:
  /// the battle's own dismiss, passed in.
  let leave: DismissAction
  /// The skills' height, in points.
  @ScaledMetric private var tall = 380.0

  init(
    fight: Fight,
    most: Double,
    leave: DismissAction,
    edge: @escaping EdgeReport
  ) {
    self.fight = fight
    self.most = most
    self.leave = leave
    self.edge = edge
  }

  var body: some View {
    if let actor = corners {
      HStack(alignment: .bottom) {
        UnitPanel(unit: actor)
          .panel()
        Spacer(minLength: 8)
        CommandMenu(fight: fight)
          .panel()
      }
      .topEdge(edge)
    } else if fight.holdsCard {
      sheet
        .frame(
          maxHeight: .infinity,
          alignment: .top
        )
        .panel()
        .topEdge(edge)
        .frame(height: min(most, tall))
    } else {
      ViewThatFits(in: .vertical) {
        sheet
          .panel()
          .topEdge(edge)
        ScrollView { sheet }
          .panel()
          .topEdge(edge)
      }
      .frame(
        maxHeight: most, alignment: .bottom
      )
    }
  }

  /// The unit on turn while its commands
  /// show, in the corners; none on any
  /// other turn or level.
  private var corners: BattleUnit? {
    guard fight.outcome == nil,
      !fight.isCommanding,
      !fight.isFoesTurn,
      fight.level == .commands
    else {
      return nil
    }
    return fight.actor
  }

  /// The panel across the foot: whose
  /// turn it is, or the outcome.
  private var sheet: some View {
    VStack(alignment: .leading, spacing: 8) {
      if let outcome = fight.outcome {
        Text(outcome)
          .font(.headline)
        HStack(spacing: 12) {
          Button("Fight again") {
            fight.restart()
          }
          .buttonStyle(.gameMain)
          Button("Leave") {
            leave()
          }
          .buttonStyle(.game)
          .testID("leave-over")
        }
      } else if fight.isCommanding {
        CommandPanel(fight: fight)
      } else if fight.isFoesTurn,
        let foe = fight.actor {
        FoePanel(fight: fight, foe: foe)
      } else if let actor = fight.actor {
        UnitTurn(fight: fight, actor: actor)
      }
    }
    .fullWidth(.leading)
  }
}
