import RuleSteward
import SwiftUI

/// The unit last picked (in the arena,
/// the turn order or the picker), on any
/// turn: its initial, name and bars, a
/// button opening its card (from 0.0.48:
/// a Status button beside its name).
/// Its name comes from the rules, so a
/// `data-` identifier.
struct PickedRow: View {
  let fight: Fight
  /// The unit picked.
  let unit: BattleUnit
  /// Whether it only sizes the picker
  /// (`TargetPicker`), unseen: no
  /// forecast (Dot's review: one for
  /// every unit), but room for the
  /// strike's outcome while a skill is
  /// picked.
  let sizes: Bool

  init(
    fight: Fight,
    unit: BattleUnit,
    sizes: Bool = false
  ) {
    self.fight = fight
    self.unit = unit
    self.sizes = sizes
  }

  var body: some View {
    Button {
      fight.openCard()
    } label: {
      HStack(alignment: .top) {
        Initial(unit: unit)
        VStack(
          alignment: .leading, spacing: 4
        ) {
          Text(verbatim: unit.unit.name)
            .font(.headline)
            .foregroundStyle(unit.side.color)
            .lineLimit(1)
            .testID("data-picked-name")
          UnitBars(
            unit: unit,
            strike: sizes
              ? nil
              : fight.projection(on: unit.id)
          )
          if sizes, fight.chosen != nil {
            Text("Knocked out")
              .font(.caption2.bold())
          }
        }
        .frame(width: 110)
      }
    }
    .buttonStyle(.plain)
    .testID("data-picked")
  }
}

/// A unit's initial in its side's color,
/// in a circle, under its portrait if it
/// has one (0.0.77's notes: Gerald's was
/// missing from the target picker). From
/// the rules, so a `data-` identifier.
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
      .overlay {
        unit.portrait(
          size: size, tight: true
        )
      }
  }
}
