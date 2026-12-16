import RuleSteward
import SwiftUI

/// The unit on turn, in the bottom left
/// corner: its initial, name and a bar
/// per layer and pool. Its name comes
/// from the rules, so a `data-`
/// identifier.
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
        UnitBars(unit: unit)
      }
      .frame(width: 110)
    }
  }
}

/// A bar per layer of `unit`, then per
/// pool (`PoolBars`), with what `strike`
/// would do to its layers, if any.
struct UnitBars: View {
  let unit: BattleUnit
  let strike: Strike?

  init(
    unit: BattleUnit,
    strike: Strike? = nil
  ) {
    self.unit = unit
    self.strike = strike
  }

  var body: some View {
    LayerBars(unit: unit, strike: strike)
    PoolBars(unit: unit)
  }
}

/// A bar per layer of `unit`, outermost
/// first, saying what's left of it (D3:
/// like a boss's bars). A foe's layers
/// not seen yet are a count. What the
/// planned strike or heal would do
/// blinks on each layer it reaches, even
/// one under the outermost (from 0.0.48's
/// feedback), then whether it knocks out
/// or exposes.
struct LayerBars: View {
  let unit: BattleUnit
  let strike: Strike?

  init(unit: BattleUnit, strike: Strike?) {
    self.unit = unit
    self.strike = strike
  }

  var body: some View {
    ForEach(
      Array(unit.rows(with: strike)
        .enumerated()),
      id: \.offset
    ) {
      switch $0.element {
      case let .layer(bar):
        LayerBarView(unit: unit, bar: bar)
      case let .unseen(count):
        Text("Unseen layers: \(count)")
          .font(.caption2)
          .foregroundStyle(.secondary)
      }
    }
    if let outcome = unit.outcome(
      of: strike
    ) {
      Text(verbatim: outcome)
        .font(.caption2.bold())
        .foregroundStyle(.red)
        .blinks()
    }
  }
}
