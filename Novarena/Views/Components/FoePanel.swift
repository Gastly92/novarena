import RuleSteward
import SwiftUI

/// A turn the game plays (a foe's, or
/// with auto battle a party unit's), a
/// step at a time: what the last step
/// did, then, on the right under the
/// thumb (from 0.0.42), with auto
/// battle the speed and Pause or Play,
/// and Next whenever the turns don't
/// play on (0.0.57's notes: it had no
/// point while they did); or the
/// counter question.
/// The log lines and names come from the
/// rules, so a `data-` identifier. They
/// sit in a box of four lines' height
/// that scrolls if a step says more (from
/// 0.0.59: the panel grew with a skill's
/// lines, and the arena jumped to keep
/// clear of it).
struct FoePanel: View {
  let fight: Fight
  /// The foe on turn.
  let foe: BattleUnit
  /// The log box's height.
  @ScaledMetric(relativeTo: .caption)
  private var logHeight = 72.0

  init(fight: Fight, foe: BattleUnit) {
    self.fight = fight
    self.foe = foe
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("\(foe.unit.name)'s turn")
        .font(.headline)
      steps
      if let ask = fight.question {
        counter(
          ask.reactor, ask.spell, ask.with
        )
      } else {
        HStack {
          Spacer()
          if fight.settings.autoParty {
            speed
            pause
          }
          if !fight.playsOn {
            Button("Next") {
              fight.advance()
            }
            .buttonStyle(.gameMain)
          }
        }
      }
    }
  }

  /// What the last step did.
  private var steps: some View {
    ScrollView {
      VStack(
        alignment: .leading, spacing: 4
      ) {
        ForEach(
          Array(fight.shown.enumerated()),
          id: \.offset
        ) {
          Text(verbatim: $0.element)
            .font(.caption.monospaced())
            .testID("data-step")
        }
      }
      .fullWidth(.leading)
    }
    .frame(height: logHeight)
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

  /// With auto battle, how fast it plays:
  /// a tap moves on to the next speed.
  private var speed: some View {
    Button {
      fight.faster()
    } label: {
      Label(
        fight.settings.speed.title,
        systemImage: "speedometer"
      )
    }
    .buttonStyle(.game)
    .testID("speed")
  }

  /// Asks whether `reactor` counters the
  /// foe's `spell`, for what `reaction`
  /// costs.
  @ViewBuilder
  private func counter(
    _ reactor: BattleUnit,
    _ spell: String,
    _ reaction: Reaction
  ) -> some View {
    let name = reactor.unit.name
    Text(verbatim: "\(name) · \(spell)")
      .font(.headline)
      .testID("data-question")
    Text(reaction.counterAsk)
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
