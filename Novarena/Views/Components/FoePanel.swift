import RuleSteward
import SwiftUI

/// A foe's turn, a step at a time: what
/// the last step did, then buttons for
/// the next step and to skip to the
/// party's turn, or the counter question.
/// The log lines and names come from the
/// rules, so a `data-` identifier.
struct FoePanel: View {
  let fight: Fight
  /// The foe on turn.
  let foe: BattleUnit

  init(fight: Fight, foe: BattleUnit) {
    self.fight = fight
    self.foe = foe
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("\(foe.unit.name)'s turn")
        .font(.headline)
      ForEach(
        Array(fight.shown.enumerated()),
        id: \.offset
      ) {
        Text(verbatim: $0.element)
          .font(.caption.monospaced())
          .testID("data-step")
      }
      if let ask = fight.question {
        counter(ask.reactor, ask.spell)
      } else {
        HStack {
          Button("Next") {
            fight.advance()
          }
          .buttonStyle(.borderedProminent)
          Spacer()
          skip
        }
      }
    }
  }

  /// Skips to the party's turn, while
  /// there are steps left.
  @ViewBuilder
  private var skip: some View {
    if !fight.isLastStep {
      Button("Skip to your turn") {
        fight.skip()
      }
    }
  }

  /// Asks whether `reactor` counters the
  /// foe's `spell`, for its mana.
  @ViewBuilder
  private func counter(
    _ reactor: BattleUnit,
    _ spell: String
  ) -> some View {
    let name = reactor.unit.name
    Text(verbatim: "\(name) · \(spell)")
      .font(.headline)
      .testID("data-question")
    Text("""
      Counter it, for \
      \(Battle.counterCost) mana?
      """)
    HStack {
      Button("Counter") {
        fight.answer(true)
      }
      .buttonStyle(.borderedProminent)
      Button("Let it through") {
        fight.answer(false)
      }
      .buttonStyle(.bordered)
    }
  }
}
