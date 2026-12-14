import RuleSteward
import SwiftUI

/// One unit in a battle: its name and kind,
/// its layers (exact for the party, in
/// percent for foes, those not seen yet
/// a count) and pools (movement
/// aside), its passives, and what the
/// picked ability would do to it. Text
/// from the rules (names, kinds) isn't
/// translated yet, so it carries a `data-`
/// identifier.
struct UnitRow: View {
  let unit: BattleUnit
  /// What the picked ability would do, a
  /// line each.
  let preview: [String]

  init(
    unit: BattleUnit,
    preview: [String] = []
  ) {
    self.unit = unit
    self.preview = preview
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(verbatim: unit.unit.name)
          .font(.headline)
          .testID("data-name-\(unit.id)")
        Text(verbatim: unit.unit.kind)
          .foregroundStyle(.secondary)
          .testID("data-kind-\(unit.id)")
      }
      gauges
      let passives = unit.unit.passives
      ForEach(
        Array(passives.enumerated()),
        id: \.offset
      ) {
        Text($0.element.says)
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      ForEach(preview, id: \.self) {
        Text($0)
          .font(.caption.bold())
          .foregroundStyle(.tint)
      }
    }
    .padding(.vertical, 2)
  }

  /// Each layer, outermost first, with
  /// what's left of it (a foe's unseen
  /// ones a count, D3); whether it's
  /// exposed or knocked out; its resource,
  /// if it has one.
  private var gauges: some View {
    VStack(alignment: .leading, spacing: 2) {
      layers
      if !unit.isUp {
        Text("Knocked out")
          .font(.caption.bold())
      } else if unit.isExposed {
        Text("Exposed")
          .font(.caption.bold())
      }
      if unit.wards > 0 {
        Text("""
          Ward \(unit.wards)/\
          \(Battle.wardHits)
          """)
          .font(.caption.bold())
      }
      pools
    }
  }

  /// Each layer shown, with what's left;
  /// a foe's unseen ones a count.
  private var layers: some View {
    ForEach(
      Array(unit.rows().enumerated()),
      id: \.offset
    ) {
      switch $0.element {
      case let .layer(bar):
        gauge(
          bar.index,
          of: unit.unit.layers[bar.index],
          left: bar.left
        )
      case let .unseen(count):
        Text("Unseen layers: \(count)")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
  }

  /// Each pool but movement, with what's
  /// in it.
  private var pools: some View {
    ForEach(
      Array(unit.unit.pools.enumerated())
        .filter {
          $0.element.kind != .movement
        },
      id: \.offset
    ) {
      Text("""
        \($0.element.kind.name) \
        \(unit.pools[$0.offset]) of \
        \($0.element.maximum)
        """)
        .font(.caption)
    }
  }

  /// A layer's name, what's left of it and
  /// its material (from the rules, so a
  /// `data-` identifier), over a bar.
  private func gauge(
    _ index: Int,
    of layer: Layer,
    left: Int
  ) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(spacing: 4) {
        Text(unit.says(index, left: left))
        Text(verbatim: layer.material.name)
          .foregroundStyle(.secondary)
          .testID("data-material")
      }
      .font(.caption)
      ProgressView(
        value: Double(left),
        total: Double(layer.points)
      )
    }
  }
}
