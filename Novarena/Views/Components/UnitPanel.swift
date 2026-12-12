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
/// pool (`PoolBars`).
struct UnitBars: View {
  let unit: BattleUnit

  init(unit: BattleUnit) {
    self.unit = unit
  }

  var body: some View {
    LayerBars(unit: unit)
    PoolBars(unit: unit)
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

/// A bar per pool of `unit` but movement
/// (the move shows that), each in its
/// kind's color, saying what's in it
/// (from 0.0.48).
struct PoolBars: View {
  let unit: BattleUnit

  init(unit: BattleUnit) {
    self.unit = unit
  }

  /// Each kind's color; others grey.
  private static let colors: [
    PoolKind: Color
  ] = [
    .stamina: .green,
    .mana: .blue,
    .charge: .orange,
  ]

  var body: some View {
    ForEach(
      Array(unit.unit.pools.enumerated())
        .filter {
          $0.element.kind != .movement
        },
      id: \.offset
    ) {
      let pool = $0.element
      let left = unit.pools[$0.offset]
      ProgressView(
        value: Double(left),
        total: Double(pool.maximum)
      )
      .tint(
        Self.colors[pool.kind] ?? .gray
      )
      .accessibilityLabel(Text("""
        \(pool.kind.name) \(left) of \
        \(pool.maximum)
        """))
    }
  }
}
