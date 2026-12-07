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
/// info open as sheets. Text from the
/// rules isn't translated yet, so it
/// carries a `data-` identifier.
struct BattleView: View {
  @State private var fight: Fight
  /// Whether the battle info sheet is up.
  @State private var showsInfo = false
  /// Whether the log is up.
  @State private var showsLog = false
  /// Where the panels over the top end on
  /// the screen, and where those over the
  /// foot begin: the arena between is
  /// clear.
  @State private var top = 0.0
  @State private var bottom = 100_000.0
  @Environment(\.dismiss)
  private var dismiss

  init(fight: Fight) {
    _fight = State(initialValue: fight)
  }

  var body: some View {
    GeometryReader { space in
      ZStack {
        ArenaView(
          fight: fight,
          clear: (top: top, bottom: bottom)
        )
        .ignoresSafeArea()
        VStack(spacing: 8) {
          header
            .bottomEdge { top = $0 }
          Spacer(minLength: 0)
          TurnCard(
            fight: fight,
            most: space.size.height / 2
          ) {
            bottom = $0
          }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 4)
      }
    }
    .toolbar(.hidden, for: .navigationBar)
    .sheet(isPresented: $fight.showsCard) {
      NavigationStack {
        UnitCardView(
          fight: fight, id: fight.card
        )
      }
    }
    .sheet(isPresented: $showsLog) {
      NavigationStack {
        LogView(fight: fight)
      }
    }
    .sheet(isPresented: $showsInfo) {
      NavigationStack {
        BattleInfoView(battle: fight.battle)
      }
    }
  }

  /// The panels over the top: the buttons,
  /// the turn order, then what the last
  /// tap showed beside the unit picked.
  private var header: some View {
    VStack(alignment: .leading, spacing: 6) {
      buttons
      order
      HStack(alignment: .top) {
        lines
        Spacer(minLength: 8)
        if let picked = fight.picked {
          PickedRow(
            fight: fight, unit: picked
          )
          .panel()
        }
      }
    }
  }

  /// Leave on the left; the log and the
  /// battle's info on the right.
  private var buttons: some View {
    HStack {
      icon("Leave", "chevron.left") {
        dismiss()
      }
      .testID("leave")
      Spacer()
      icon("Log", "list.bullet.rectangle") {
        showsLog = true
      }
      icon("Battle info", "info.circle") {
        showsInfo = true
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
    .buttonStyle(.bordered)
    .buttonBorderShape(.circle)
    .background(
      .regularMaterial, in: .circle
    )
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
    }
  }
}
