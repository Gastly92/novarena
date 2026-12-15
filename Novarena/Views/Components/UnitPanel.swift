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
    if let outcome {
      Text(outcome)
        .font(.caption2.bold())
        .foregroundStyle(.red)
        .blinks()
    }
  }

  /// What the strike would leave it, if
  /// more than worn: knocked out, or
  /// exposed. Or, landing on a layer not
  /// seen yet, that it does (0.0.51: the
  /// layer itself stays hidden).
  private var outcome: LocalizedStringKey? {
    guard let strike, strike.hit == unit.id
    else { return nil }
    if strike.knocksOut {
      return "Knocked out"
    }
    if strike.exposes {
      return "Exposed"
    }
    return unit.hitsHidden(strike)
      ? "Hits a hidden layer" : nil
  }
}

/// One layer's bar: what it keeps in the
/// tint, then what the strike would take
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
/// thinner (0.0.49's feedback).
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
      .padding(.vertical, 2)
      .accessibilityElement()
      .accessibilityLabel(Text("""
        \(pool.kind.name) \(left) of \
        \(pool.maximum)
        """))
    }
  }
}
