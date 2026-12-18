import RuleSteward
import SwiftUI

/// The head of the turn order, over its
/// row (from 0.0.55's notes: like other
/// tactics games, whose turn it is and
/// how it stands are one piece, not
/// apart): the unit on turn's portrait,
/// larger, with its name and bars (its
/// layers, then its pools); on the
/// commander's turn, the crown; nothing
/// once the battle is over. Names come
/// from the rules, so a `data-`
/// identifier.
struct TurnHead: View {
  let fight: Fight
  @ScaledMetric private var size = 48.0

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    if fight.outcome != nil {
      EmptyView()
    } else if fight.isCommanding {
      HStack(spacing: 8) {
        mark(Side.party.color) {
          Image(systemName: "crown.fill")
            .accessibilityHidden(true)
        }
        Text("Commander")
          .font(.headline)
          .testID("head-commander")
      }
    } else if let unit = fight.actor {
      row(unit)
    }
  }

  /// `unit`'s portrait, then its name
  /// over its bars.
  private func row(
    _ unit: BattleUnit
  ) -> some View {
    HStack(alignment: .top, spacing: 8) {
      mark(unit.side.color) {
        Text(verbatim: unit.initial)
          .testID("data-head-initial")
      }
      VStack(
        alignment: .leading, spacing: 4
      ) {
        Text(verbatim: unit.unit.name)
          .font(.headline)
          .foregroundStyle(unit.side.color)
          .lineLimit(1)
          .testID("data-head-name")
        UnitBars(unit: unit)
      }
      .frame(width: 140)
    }
  }

  /// `content` in white on a circle of
  /// `color`, the head's size.
  private func mark<Content: View>(
    _ color: Color,
    content: () -> Content
  ) -> some View {
    content()
      .font(.title2.bold())
      .foregroundStyle(.white)
      .frame(width: size, height: size)
      .background(Circle().fill(color))
  }
}
