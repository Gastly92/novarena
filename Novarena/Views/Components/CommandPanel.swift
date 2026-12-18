import RuleSteward
import SwiftUI

/// The party's commander's turn, like a
/// unit's skills, at one height (0.0.54's
/// notes): pick an order (restore or
/// ward), then an ally, by a tap in the
/// arena or on its portrait or with the
/// target picker; the orders scroll, and
/// at the foot the button to give the
/// order and what it would do, or what to
/// pick. Or pass. Names come from the
/// rules, so they carry a `data-`
/// identifier.
struct CommandPanel: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Text("Your commander's turn")
          .font(.headline)
        Spacer()
        Button("Pass") {
          fight.command(.pass)
        }
        .buttonStyle(.game)
      }
      TargetPicker(fight: fight)
      ScrollView {
        VStack(
          alignment: .leading, spacing: 8
        ) {
          ForEach(
            OrderKind.allCases, id: \.self
          ) {
            order($0)
          }
        }
        .fullWidth(.leading)
      }
      foot
    }
  }

  /// The foot: the order aimed, or, with
  /// one picked, how to pick the ally.
  @ViewBuilder
  private var foot: some View {
    if let title = fight.orderTitle {
      planned(title)
    } else if fight.ordered != nil {
      Text("""
        Pick an ally: tap it, or step \
        with the arrows
        """)
        .font(.caption)
        .foregroundStyle(.secondary)
    }
  }

  /// The order aimed at an ally: a button
  /// giving it (`title`), off if it can't
  /// go there, and what it would do, or
  /// why not.
  private func planned(
    _ title: String
  ) -> some View {
    VStack(alignment: .leading) {
      Button(title) {
        fight.giveOrder()
      }
      .buttonStyle(.gameMain)
      .disabled(fight.plannedOrder == nil)
      .testID("give-order")
      if let says = fight.orderSays {
        Text(says)
          .font(.caption)
          .foregroundStyle(.secondary)
          .testID("order-says")
      }
    }
  }

  /// An order to pick, with what it does;
  /// the picked one is checked.
  private func order(
    _ kind: OrderKind
  ) -> some View {
    Button {
      fight.pick(kind)
    } label: {
      HStack {
        VStack(alignment: .leading) {
          kind.title
          kind.says
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        Spacer()
        if fight.ordered == kind {
          Image(systemName: "checkmark")
            .accessibilityHidden(true)
        }
      }
    }
    .testID("order-\(kind)")
  }
}

extension OrderKind {
  /// Its name.
  var title: Text {
    self == .restore
      ? Text("Restore") : Text("Ward")
  }

  /// What it does.
  var says: Text {
    self == .restore
      ? Text("""
        Gives back a quarter of an ally's \
        outermost worn layer
        """)
      : Text("""
        Soaks an ally's next 3 hits, once \
        a battle each
        """)
  }
}
