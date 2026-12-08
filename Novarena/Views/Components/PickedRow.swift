import RuleSteward
import SwiftUI

/// The unit last picked (in the arena or
/// the turn order), on any turn, with
/// Info for its card, kept on one line
/// (from 0.0.37, it wrapped to "Inf"
/// and "o"). Its name comes from the
/// rules, so a `data-` identifier.
struct PickedRow: View {
  let fight: Fight
  /// The unit picked.
  let unit: BattleUnit

  init(fight: Fight, unit: BattleUnit) {
    self.fight = fight
    self.unit = unit
  }

  var body: some View {
    HStack {
      Initial(unit: unit)
      Text(verbatim: unit.unit.name)
        .lineLimit(1)
        .testID("data-picked")
      Spacer()
      Button(
        "Info", systemImage: "info.circle"
      ) {
        fight.openCard()
      }
      .buttonStyle(.game)
      .fixedSize()
      .testID("info")
    }
  }
}

/// A unit's initial in its side's color,
/// in a circle. From the rules, so a
/// `data-` identifier.
struct Initial: View {
  let unit: BattleUnit
  @ScaledMetric private var size = 36.0

  init(unit: BattleUnit) {
    self.unit = unit
  }

  var body: some View {
    Text(verbatim: unit.initial)
      .font(.headline)
      .foregroundStyle(.white)
      .testID("data-initial")
      .frame(width: size, height: size)
      .background(
        Circle().fill(unit.side.color)
      )
  }
}
