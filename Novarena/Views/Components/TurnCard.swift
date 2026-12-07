import RuleSteward
import SwiftUI

/// The turn card at the foot of the
/// battle: what the last tap showed and
/// what just happened, the unit last
/// picked (with Info), then whose turn it
/// is: a party unit's (`UnitTurn`), the
/// commander's, a foe's, or the outcome
/// once the battle is over.
struct TurnCard: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      lines
      if fight.outcome == nil,
        let picked = fight.picked {
        PickedRow(fight: fight, unit: picked)
        Divider()
      }
      turn
    }
    .fullWidth(.leading)
    .padding()
  }

  /// Whose turn it is, or the outcome.
  @ViewBuilder
  private var turn: some View {
    if let outcome = fight.outcome {
      Text(outcome)
        .font(.headline)
      Button("Fight again") {
        fight.restart()
      }
      .buttonStyle(.borderedProminent)
    } else if fight.isCommanding {
      CommandPanel(fight: fight)
    } else if fight.isFoesTurn,
      let foe = fight.actor {
      FoePanel(fight: fight, foe: foe)
    } else if let actor = fight.actor {
      UnitTurn(fight: fight, actor: actor)
    }
  }

  /// What the last tap showed, and what
  /// just happened, a line each (later,
  /// the animation's subtitle).
  @ViewBuilder
  private var lines: some View {
    if let note = fight.note {
      Text(note)
        .font(.caption)
        .testID("note")
    }
    ForEach(
      Array(fight.subtitle.enumerated()),
      id: \.offset
    ) {
      Text(verbatim: $0.element)
        .font(.caption.monospaced())
        .foregroundStyle(.secondary)
        .testID("data-subtitle")
    }
  }
}
