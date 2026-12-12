import RuleSteward
import SwiftUI

/// The matchup, as a battle begins: the
/// party against the foes, side by side,
/// with Begin (from 0.0.47: a foe going
/// first was jarring). A panel in the
/// middle of the screen, the battle
/// dimmed behind it. Names come from the
/// rules, so they carry a `data-`
/// identifier.
struct MatchupPanel: View {
  let fight: Fight
  /// Closes the panel: the battle begins.
  let begin: @MainActor () -> Void

  init(
    fight: Fight,
    begin: @escaping @MainActor () -> Void
  ) {
    self.fight = fight
    self.begin = begin
  }

  var body: some View {
    VStack(spacing: 16) {
      Text("The matchup")
        .font(.headline)
        .accessibilityAddTraits(.isHeader)
        .testID("matchup-title")
      HStack(alignment: .center) {
        side(.party)
        Text("vs")
          .font(.title3.bold())
          .foregroundStyle(.secondary)
        side(.foes)
      }
      Button("Begin", action: begin)
        .buttonStyle(.gameMain)
        .testID("begin")
    }
    .panel()
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(.isModal)
    .padding(24)
    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity
    )
    .background(Look.ground.opacity(0.7))
  }

  /// `side`'s units, one under the other.
  private func side(
    _ side: Side
  ) -> some View {
    VStack(
      alignment: .leading, spacing: 10
    ) {
      ForEach(fight.units(side)) {
        member($0)
      }
    }
    .fullWidth(.leading)
  }

  /// A unit: its initial, with its name
  /// over its kind.
  private func member(
    _ unit: BattleUnit
  ) -> some View {
    HStack {
      Initial(unit: unit)
      VStack(alignment: .leading) {
        Text(verbatim: unit.unit.name)
          .font(.subheadline.bold())
          .testID("data-matchup-name")
        Text(verbatim: unit.unit.kind)
          .font(.caption)
          .foregroundStyle(.secondary)
          .testID("data-matchup-kind")
      }
      .lineLimit(1)
      .minimumScaleFactor(0.8)
    }
  }
}
