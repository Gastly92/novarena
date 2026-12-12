import RuleSteward
import SwiftUI

/// The unit on turn, in the bottom left
/// corner: its initial, name and a bar
/// per layer. Its name comes from the
/// rules, so a `data-` identifier.
struct UnitPanel: View {
  /// The unit on turn.
  let unit: BattleUnit

  init(unit: BattleUnit) {
    self.unit = unit
  }

  var body: some View {
    HStack(alignment: .top) {
      Initial(unit: unit)
      VStack(
        alignment: .leading, spacing: 4
      ) {
        Text(verbatim: unit.unit.name)
          .font(.headline)
          .testID("data-actor")
        LayerBars(unit: unit)
      }
      .frame(width: 110)
    }
  }
}

/// A bar per layer of `unit`, outermost
/// first, saying what's left of it.
struct LayerBars: View {
  let unit: BattleUnit

  init(unit: BattleUnit) {
    self.unit = unit
  }

  var body: some View {
    ForEach(
      Array(unit.unit.layers.enumerated()),
      id: \.offset
    ) {
      let left = unit.layers[$0.offset]
      ProgressView(
        value: Double(left),
        total: Double($0.element.points)
      )
      .accessibilityLabel(
        Text(unit.says(
          $0.offset, left: left
        ))
      )
    }
  }
}
