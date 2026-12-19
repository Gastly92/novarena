import RuleSteward
import SwiftUI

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
/// not seen yet don't show. What the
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
      unit.rows(with: strike),
      id: \.index
    ) {
      LayerBarView(unit: unit, bar: $0)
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

/// One layer's bar, after its material's
/// symbol: what it keeps in the tint,
/// then what the strike would take
/// (red) or the heal mend (green),
/// blinking; edged in red, blinking, if
/// the strike breaks it.
struct LayerBarView: View {
  let unit: BattleUnit
  let bar: LayerBar

  init(unit: BattleUnit, bar: LayerBar) {
    self.unit = unit
    self.bar = bar
  }

  var body: some View {
    HStack(spacing: 4) {
      BarIcon(
        name: unit.unit.layers[bar.index]
          .material.icon
      )
      track
    }
  }

  /// The bar itself.
  private var track: some View {
    GeometryReader { proxy in
      let width = proxy.size.width
      HStack(spacing: 0) {
        Rectangle()
          .fill(.tint)
          .frame(width: width * bar.kept)
        Rectangle()
          .fill(bar.mends ? .green : .red)
          .frame(width: width * bar.change)
          .blinks()
        Spacer(minLength: 0)
      }
    }
    .frame(height: 5)
    .background(.quaternary)
    .clipShape(.capsule)
    .overlay {
      Capsule()
        .stroke(
          .red, lineWidth: bar.breaks ? 1 : 0
        )
        .blinks()
    }
    .padding(.vertical, 2)
    .accessibilityElement()
    .accessibilityLabel(
      Text(unit.says(
        bar.index, left: bar.left
      ))
    )
    .accessibilityValue(after)
  }

  /// What it would have after the strike,
  /// if it touches it.
  private var after: Text {
    Text(bar.after.map {
      unit.says(bar.index, left: $0)
    } ?? "")
  }
}

/// A bar per pool of `unit` but movement
/// (the move shows that), each in its
/// kind's color, saying what's in it
/// (from 0.0.48); as thick as a layer's
/// bar, so the last bar doesn't look
/// thinner (0.0.49's feedback). Each has
/// its kind's symbol beside it, so it
/// can't pass for a layer (from 0.0.59;
/// its name made rows uneven); a foe's
/// don't show (`BattleUnit.shownPools`,
/// from 0.0.55's notes).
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
    ForEach(unit.shownPools, id: \.self) {
      bar(
        unit.unit.pools[$0],
        left: unit.pools[$0]
      )
    }
  }

  /// `pool`'s symbol beside its bar,
  /// `left` of it full.
  private func bar(
    _ pool: Pool,
    left: Int
  ) -> some View {
    HStack(spacing: 4) {
      BarIcon(name: pool.kind.icon)
      GeometryReader { proxy in
        Rectangle()
          .fill(
            Self.colors[pool.kind] ?? .gray
          )
          .frame(
            width: proxy.size.width
              * Double(left)
              / Double(max(pool.maximum, 1))
          )
      }
      .frame(height: 5)
      .background(.quaternary)
      .clipShape(.capsule)
    }
    .padding(.vertical, 2)
    .accessibilityElement()
    .accessibilityLabel(Text("""
      \(pool.kind.name) \(left) of \
      \(pool.maximum)
      """))
  }
}

/// A bar's symbol (`Material.icon`,
/// `PoolKind.icon`), small and all the
/// same width, so bars line up.
struct BarIcon: View {
  let name: String
  @ScaledMetric private var width = 12.0

  init(name: String) {
    self.name = name
  }

  var body: some View {
    Image(systemName: name)
      .font(.caption2)
      .imageScale(.small)
      .foregroundStyle(.secondary)
      .frame(width: width)
      .accessibilityHidden(true)
  }
}
