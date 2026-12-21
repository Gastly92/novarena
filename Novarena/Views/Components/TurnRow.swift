import RuleSteward
import SwiftUI

/// The turn order as one row of small
/// portraits (from 0.0.57, in its own
/// box beside whose turn it is,
/// `TurnHead`), all the same size (from
/// 0.0.47: names made the commander's
/// wider, and a heading said whose turn
/// it was after): the order after the
/// turn being planned, with where the unit
/// on turn lands circled (or, on the
/// commander's or a foe's turn, as it
/// stands), the commander's turn among
/// them. What won't fit stays in the
/// same row: a button at its end moves
/// the row along to the rest, then back
/// to the start (from 0.0.47: it opened
/// more rows, and a battle may later
/// have many units). Initials come from
/// the rules, so they carry a `data-`
/// identifier.
struct TurnRow: View {
  let fight: Fight
  @ScaledMetric private var size = 30.0

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    // Each forecasts the turn: once here,
    // not per row tried or per portrait.
    let all = fight.seats
    let lands = !fight.queueAfter.isEmpty
    let from = min(
      fight.orderFrom,
      max(all.count - 1, 0)
    )
    return ViewThatFits(in: .horizontal) {
      ForEach(
        Array(
          stride(
            from: all.count - from,
            to: 0,
            by: -1
          )
        ),
        id: \.self
      ) { shown in
        HStack(spacing: 6) {
          seats(
            all.dropFirst(from)
              .prefix(shown),
            lands: lands
          )
          end(
            from: from,
            shown: shown,
            of: all.count
          )
        }
      }
    }
    .fullWidth(.leading)
  }

  /// The button at the row's end, with
  /// `shown` seats from `from` on show of
  /// `count`: on to the rest, when there
  /// are more; back to the start once at
  /// the end; none when they all fit.
  @ViewBuilder
  private func end(
    from: Int,
    shown: Int,
    of count: Int
  ) -> some View {
    if from + shown < count {
      toggle("More") {
        fight.orderFrom = from + shown
      } mark: {
        Text("+\(count - from - shown)")
      }
      .testID("order-more")
    } else if from > 0 {
      toggle("Back to the start") {
        fight.orderFrom = 0
      } mark: {
        Image(systemName: "chevron.left")
          .accessibilityHidden(true)
      }
      .testID("order-start")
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

  /// A seat-sized button showing `mark`
  /// in a grey circle, named `title` for
  /// VoiceOver.
  private func toggle<Mark: View>(
    _ title: LocalizedStringKey,
    action: @escaping @MainActor () -> Void,
    mark: () -> Mark
  ) -> some View {
    Button(action: action) {
      circle(.gray) { mark() }
    }
    .buttonStyle(.plain)
    .accessibilityLabel(title)
  }

  /// `mark` in white on a circle of
  /// `color`, a seat's size.
  private func circle<Mark: View>(
    _ color: Color,
    mark: () -> Mark
  ) -> some View {
    mark()
      .font(.headline)
      .foregroundStyle(.white)
      .frame(width: size, height: size)
      .background(Circle().fill(color))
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
      circle(Side.party.color) {
        Image(systemName: "crown.fill")
          .accessibilityLabel("Commander")
      }
    }
  }

  /// A unit's portrait in its side's
  /// color, named for VoiceOver (and the
  /// tests). A tap picks the unit, as a
  /// tap on it in the arena does
  /// (`Fight.select`), so units crowded
  /// together are easy to tell apart; a
  /// long press opens its card.
  private func portrait(
    _ unit: BattleUnit,
    at place: Int,
    lands: Bool
  ) -> some View {
    circle(unit.side.color) {
      Text(verbatim: unit.initial)
        .accessibilityLabel(
          Text(verbatim: unit.unit.name)
        )
        .testID("data-order-\(place)")
    }
    .overlay {
      unit.portrait(size: size, tight: true)
    }
    .overlay {
      if lands {
        Circle()
          .stroke(.primary, lineWidth: 3)
      }
    }
    .contentShape(.rect)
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
