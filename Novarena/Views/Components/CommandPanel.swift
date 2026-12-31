import RuleSteward
import SwiftUI

/// The party's commander's turn, the
/// main thing the player does while
/// units fight by themselves (0.0.64's
/// notes: it should look the part). Under
/// a crowned heading with Pass, the ally
/// picked (a tap in the arena or on its
/// portrait, or the arrows), then the
/// orders as tiles side by side, the
/// picked one lit, one that can't go to
/// the ally picked dimmed; at the foot a
/// wide button to give the order and
/// what it would do, or what to pick.
/// Names come from the rules, so they
/// carry a `data-` identifier.
struct CommandPanel: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    VStack(alignment: .leading) {
      HStack {
        Label(
          "Your commander's turn",
          systemImage: "crown.fill"
        )
        .font(.headline)
        .foregroundStyle(Look.gold)
        Spacer()
        Button("Pass") {
          fight.command(.pass)
        }
        .buttonStyle(.game)
      }
      TargetPicker(fight: fight)
      HStack(spacing: 10) {
        ForEach(
          OrderKind.allCases, id: \.self
        ) {
          order($0)
        }
      }
      .wrapsText()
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
    } else {
      Text("Pick an order, then an ally")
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
      Button {
        fight.giveOrder()
      } label: {
        Text(title)
          .font(.headline)
          .fullWidth()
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

  /// An order to pick, a tile: its icon
  /// and name, and what it does. The
  /// picked one is lit; one that can't go
  /// to the ally picked is dimmed.
  private func order(
    _ kind: OrderKind
  ) -> some View {
    let picked = fight.ordered == kind
    let shape = RoundedRectangle(
      cornerRadius: 10
    )
    return Button {
      fight.pick(kind)
    } label: {
      VStack(alignment: .leading) {
        Label {
          kind.title
        } icon: {
          Image(systemName: kind.icon)
        }
        .font(.headline)
        .foregroundStyle(Look.gold)
        kind.says
          .font(.caption)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.leading)
      }
      .padding(10)
      .frame(
        maxWidth: .infinity,
        maxHeight: .infinity,
        alignment: .topLeading
      )
      .background(
        picked ? Look.slate : Look.ground,
        in: shape
      )
      .overlay {
        shape.strokeBorder(
          picked ? Look.gold : Look.slate,
          lineWidth: picked ? 2 : 1
        )
      }
    }
    .buttonStyle(.plain)
    .opacity(fight.offers(kind) ? 1 : 0.5)
    .accessibilityAddTraits(
      picked ? .isSelected : []
    )
    .testID("order-\(kind)")
  }
}

extension OrderKind {
  /// Its name.
  var title: Text {
    self == .restore
      ? Text("Restore") : Text("Ward")
  }

  /// Its icon, an SF Symbol.
  var icon: String {
    self == .restore
      ? "cross.case.fill" : "shield.fill"
  }

  /// What it does.
  var says: Text {
    self == .restore
      ? Text("""
        Gives back a quarter of an ally's \
        outermost worn or broken layer; \
        what's left over mends the next. A \
        broken body comes first
        """)
      : Text("""
        Soaks an ally's next 3 hits, once \
        a battle each
        """)
  }
}
