import RuleSteward
import SwiftUI

/// The turn order as a row of portraits:
/// the order after the turn being
/// planned, named for the unit on turn,
/// with where it lands circled (or, on the
/// commander's or a foe's turn, as it
/// stands), the commander's turn among
/// them. What won't fit in a row folds
/// behind a button that opens it all,
/// over as many rows as it takes. Names
/// come from the rules, so they carry a
/// `data-` identifier.
struct TurnRow: View {
  let fight: Fight
  @ScaledMetric private var size = 36.0

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    // Each forecasts the turn: once here,
    // not per row tried or per portrait.
    let all = fight.seats
    let lands = !fight.queueAfter.isEmpty
    return VStack(
      alignment: .leading, spacing: 4
    ) {
      Group {
        if let actor = fight.actor, lands {
          Text("""
            Turn order after \
            \(actor.unit.name)'s turn
            """)
        } else {
          Text("Turn order")
        }
      }
      .testID("turn-title")
      .font(.caption)
      .foregroundStyle(.secondary)
      if fight.showsOrder {
        Flow {
          seats(all[...], lands: lands)
          fold
        }
      } else {
        row(all, lands: lands)
      }
    }
    .fullWidth(.leading)
  }

  /// As many of `all` as fit in one row,
  /// with a button for the rest when they
  /// don't all fit (from 0.0.33: a row
  /// that scrolled cut the last seat in
  /// half, and the ring round the unit on
  /// turn top and bottom). `lands`: the
  /// order is the one after the turn being
  /// planned, so where the unit on turn
  /// lands is circled.
  private func row(
    _ all: [Seat],
    lands: Bool
  ) -> some View {
    let count = all.count
    return ViewThatFits(in: .horizontal) {
      ForEach(
        Array(
          stride(from: count, to: 0, by: -1)
        ),
        id: \.self
      ) { shown in
        HStack(alignment: .top, spacing: 8) {
          seats(
            all.prefix(shown), lands: lands
          )
          if shown < count {
            more(count - shown)
          }
        }
      }
    }
  }

  /// The portraits `list` holds, side by
  /// side.
  private func seats(
    _ list: ArraySlice<Seat>,
    lands: Bool
  ) -> some View {
    ForEach(
      Array(list.enumerated()),
      id: \.offset
    ) {
      seat($0.element, lands: lands)
    }
  }

  /// Opens the whole order: a seat
  /// saying how many more there are.
  private func more(
    _ hidden: Int
  ) -> some View {
    toggle("More") {
      fight.showsOrder = true
    } mark: {
      Text("+\(hidden)")
    }
    .testID("order-more")
  }

  /// Folds the order back into a row.
  private var fold: some View {
    toggle("Less") {
      fight.showsOrder = false
    } mark: {
      Image(systemName: "chevron.up")
        .accessibilityHidden(true)
    }
    .testID("order-less")
  }

  /// A seat-sized button: `mark` in a grey
  /// circle, `says` under it.
  private func toggle<Mark: View>(
    _ says: LocalizedStringKey,
    action: @escaping @MainActor () -> Void,
    mark: () -> Mark
  ) -> some View {
    Button(action: action) {
      VStack(spacing: 2) {
        mark()
          .font(.headline)
          .foregroundStyle(.white)
          .frame(width: size, height: size)
          .background(Circle().fill(.gray))
        Text(says)
          .font(.caption2)
          .lineLimit(1)
      }
    }
    .buttonStyle(.plain)
  }

  /// A seat's portrait: a unit's (circled
  /// where the unit on turn lands, once
  /// there's a plan), or the commander's.
  @ViewBuilder
  private func seat(
    _ seat: Seat,
    lands: Bool
  ) -> some View {
    switch seat {
    case let .unit(unit, place):
      portrait(
        unit,
        at: place,
        lands: lands
          && unit.id == fight.actor?.id
      )
    case .commander:
      commander
    }
  }

  /// The commander's portrait: a crown in
  /// the party's color.
  private var commander: some View {
    VStack(spacing: 2) {
      Image(systemName: "crown.fill")
        .font(.headline)
        .foregroundStyle(.white)
        .accessibilityHidden(true)
        .frame(width: size, height: size)
        .background(
          Circle().fill(Side.party.color)
        )
      Text("Commander")
        .font(.caption2)
        .lineLimit(1)
        .testID("order-commander")
    }
  }

  /// A unit's initial in its side's color,
  /// with its name under it. A tap picks
  /// the unit, as a tap on it in the arena
  /// does (`Fight.select`), so units
  /// crowded together are easy to tell
  /// apart; a long press opens its card.
  private func portrait(
    _ unit: BattleUnit,
    at place: Int,
    lands: Bool
  ) -> some View {
    VStack(spacing: 2) {
      Text(verbatim: unit.initial)
        .font(.headline)
        .foregroundStyle(.white)
        .testID("data-initial")
        .frame(width: size, height: size)
        .background(
          Circle().fill(unit.side.color)
        )
        .overlay {
          if lands {
            Circle()
              .stroke(.primary, lineWidth: 3)
          }
        }
      Text(verbatim: unit.unit.name)
        .font(.caption2)
        .lineLimit(1)
        .testID("data-order-\(place)")
    }
    .contentShape(.rect)
    // Its initial and name stay elements
    // of their own, for the tests.
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(.isButton)
    .onTapGesture {
      fight.select(unit.id)
    }
    .onLongPressGesture(
      perform: inspecting(unit.id)
    )
    .accessibilityAction(
      named: "Inspect",
      inspecting(unit.id)
    )
  }

  /// Opens unit `id`'s card: a long press
  /// on its portrait, or VoiceOver's
  /// Inspect.
  private func inspecting(
    _ id: Int
  ) -> () -> Void {
    { fight.inspect(id) }
  }
}

extension Side {
  /// The side's color on the battle
  /// screen.
  var color: Color {
    self == .party ? .blue : .red
  }
}

extension BattleUnit {
  /// The first letter of its name, for its
  /// portrait and token.
  var initial: String {
    String(unit.name.prefix(1))
  }
}
