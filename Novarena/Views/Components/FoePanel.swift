import RuleSteward
import SwiftUI

/// A turn the game plays (a foe's, or
/// with auto battle a party unit's), a
/// step at a time: what the last step
/// did, then, on the right under the
/// thumb (from 0.0.42), Pause or Play
/// (auto battle) and Next; or the
/// counter question.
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
          Spacer()
          if fight.settings.autoParty {
            pause
          }
          Button("Next") {
            fight.advance()
          }
          .buttonStyle(.gameMain)
        }
      }
    }
  }

  /// With auto battle, Pause stops the
  /// turns playing by themselves (Next
  /// then steps through), Play lets them
  /// run on.
  private var pause: some View {
    let title: LocalizedStringKey =
      fight.paused ? "Play" : "Pause"
    let icon = fight.paused
      ? "play.fill" : "pause.fill"
    return Button(title, systemImage: icon) {
      fight.paused.toggle()
    }
    .buttonStyle(.game)
    .testID("pause")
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
      .buttonStyle(.gameMain)
      Button("Let it through") {
        fight.answer(false)
      }
      .buttonStyle(.game)
    }
  }
}
