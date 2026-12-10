import RuleSteward
import SwiftUI

/// A battle: the arena fills the whole
/// screen, edge to edge, turned so its
/// length runs up the phone, with small
/// panels drawn over it (from 0.0.36: the
/// arena should take all the screen, as
/// in Final Fantasy Tactics Advance).
/// Over the top: Leave, the log and the
/// battle's info; the turn order with
/// Zones; what the last tap showed and
/// the unit picked. Over the foot, the turn
/// (`TurnCard`). The camera keeps the unit
/// on turn in what they leave clear. The
/// log, a unit's card and the battle's
/// info open as panels over it all
/// (`GameSheet`). Text from the rules
/// isn't translated yet, so it carries a
/// `data-` identifier.
struct BattleView: View {
  /// A panel opened over the battle (a
  /// unit's card opens with the fight's
  /// `showsCard`): the log, the battle's
  /// info, or asking before leaving.
  enum Shown {
    case log, info, leave
  }

  @State private var fight: Fight
  /// The panel open over the battle, if
  /// any.
  @State private var shown: Shown?
  /// Where the panels over the top end on
  /// the screen, and where those over the
  /// foot begin: the arena between is
  /// clear.
  @State private var top = 0.0
  @State private var bottom = 100_000.0
  @Environment(\.dismiss)
  private var dismiss

  init(fight: Fight, shown: Shown? = nil) {
    _fight = State(initialValue: fight)
    _shown = State(initialValue: shown)
  }

  var body: some View {
    GeometryReader { space in
      ZStack {
        ArenaView(
          fight: fight,
          clear: (top: top, bottom: bottom)
        )
        .ignoresSafeArea()
        .accessibilityHidden(isOpen)
        if !isOpen {
          panels(most: space.size.height / 2)
        }
      }
    }
    .overlay { opened }
    .toolbar(.hidden, for: .navigationBar)
  }

  /// Whether a panel is open over the
  /// battle: VoiceOver then reads only
  /// the panel, as with an iOS sheet, so
  /// the battle's own panels go and the
  /// arena is hidden from it (hiding the
  /// panels left their buttons, Leave
  /// and all, reachable).
  private var isOpen: Bool {
    fight.showsCard || shown != nil
  }

  /// The panel open over the battle: a
  /// unit's card, the log, the battle's
  /// info, or asking before leaving.
  @ViewBuilder
  private var opened: some View {
    if fight.showsCard {
      UnitCardView(
        fight: fight, id: fight.card
      ) {
        fight.showsCard = false
      }
    } else if shown == .log {
      LogView(fight: fight) {
        shown = nil
      }
    } else if shown == .info {
      BattleInfoView(battle: fight.battle) {
        shown = nil
      }
    } else if shown == .leave {
      LeavePanel {
        shown = nil
      }
    }
  }

  /// The panels over the arena: the top
  /// ones, and the turn's, which may take
  /// up to `most` points.
  private func panels(
    most: Double
  ) -> some View {
    VStack(spacing: 8) {
      header
        .bottomEdge { top = $0 }
      Spacer(minLength: 0)
      TurnCard(fight: fight, most: most) {
        bottom = $0
      }
    }
    .padding(.horizontal, 8)
    .padding(.bottom, 4)
  }

  /// The panels over the top: the buttons
  /// (with the target picker on a party
  /// unit's turn), the turn order, the
  /// unit picked on other turns, on the
  /// right, then what the last tap
  /// showed.
  private var header: some View {
    VStack(
      alignment: .trailing, spacing: 6
    ) {
      buttons
      order
      if !fight.picks,
        let picked = fight.picked {
        PickedRow(
          fight: fight, unit: picked
        )
        .panel()
      }
      lines
    }
  }

  /// Leave on the left; the log and the
  /// battle's info on the right; the
  /// target picker between, on a party
  /// unit's turn.
  private var buttons: some View {
    HStack {
      icon("Leave", "chevron.left") {
        if fight.asksToLeave {
          shown = .leave
        } else {
          dismiss()
        }
      }
      .testID("leave")
      Spacer(minLength: 0)
      if fight.picks {
        TargetPicker(fight: fight)
        Spacer(minLength: 0)
      }
      icon("Log", "list.bullet.rectangle") {
        shown = .log
      }
      icon("Battle info", "info.circle") {
        shown = .info
      }
    }
  }

  /// The turn order, with the zones'
  /// toggle beside it.
  private var order: some View {
    HStack(alignment: .bottom) {
      TurnRow(fight: fight)
      Toggle(
        "Zones",
        systemImage: "scope",
        isOn: $fight.showsZones
      )
      .toggleStyle(.button)
      .font(.caption)
    }
    .panel()
  }

  /// A round button showing `image`,
  /// named `title` for VoiceOver.
  private func icon(
    _ title: LocalizedStringKey,
    _ image: String,
    action: @escaping @MainActor () -> Void
  ) -> some View {
    Button(
      title,
      systemImage: image,
      action: action
    )
    .labelStyle(.iconOnly)
    .buttonStyle(.gameRound)
  }

  /// What the last tap showed, and what
  /// just happened, a line each (later,
  /// the animation's subtitle), in a
  /// panel when there's any.
  @ViewBuilder
  private var lines: some View {
    if fight.note != nil
      || !fight.subtitle.isEmpty {
      VStack(
        alignment: .leading, spacing: 2
      ) {
        if let note = fight.note {
          Text(note)
            .font(.caption)
            .testID("note")
        }
        ForEach(
          Array(fight.subtitle.enumerated()),
          id: \.offset
        ) {
          Text(verbatim: $0.element)
            .font(.caption.monospaced())
            .foregroundStyle(.secondary)
            .testID("data-subtitle")
        }
      }
      .panel()
      .fullWidth(.leading)
    }
  }
}
