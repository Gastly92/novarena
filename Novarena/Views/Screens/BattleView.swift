import QuartzCore
import RuleSteward
import SwiftUI

/// A battle: the arena fills the whole
/// screen, edge to edge, turned so its
/// length runs up the phone, with small
/// panels drawn over it (from 0.0.36: the
/// arena should take all the screen, as
/// in Final Fantasy Tactics Advance).
/// Over the top: the turn order, with
/// the menu beside it (the log, the
/// battle's info, zones and Leave; from
/// 0.0.47, one button for a row of
/// them); what the last tap showed and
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
  /// `showsCard`): the matchup, as it
  /// begins; the menu, under its button;
  /// the log, the battle's info, or
  /// asking before leaving.
  enum Shown {
    case matchup, menu, log, info, leave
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
  /// The menu button's least height: a
  /// seat of the turn order's, so it
  /// keeps its height once the order
  /// goes (0.0.66's notes: it shrank when
  /// the battle was won).
  @ScaledMetric private var seat = 30.0
  @Environment(\.soundtrack)
  private var music
  @Environment(\.dismiss)
  private var dismiss

  /// Builds nothing into `fight`: a
  /// screen built again (a link's
  /// destination is) mustn't open the
  /// matchup again (Dot's review). A
  /// fight opening on it says so itself
  /// (`Fight.onMatchup`).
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
    .onAppear { music?.battle = true }
    .onDisappear { music?.battle = false }
    .toolbar(.hidden, for: .navigationBar)
    .task(id: fight.playback) {
      await fight.playOn(
        now: CACurrentMediaTime
      ) {
        let slept: Void? = try? await Task
          .sleep(for: .seconds($0))
        return slept != nil
      }
    }
  }

  /// Whether a panel is open over the
  /// battle: VoiceOver then reads only
  /// the panel, as with an iOS sheet, so
  /// the battle's own panels go and the
  /// arena is hidden from it (hiding the
  /// panels left their buttons, Leave
  /// and all, reachable).
  private var isOpen: Bool {
    fight.showsCard
      || shown != nil && shown != .menu
  }

  /// The panel open over the battle: a
  /// unit's card, the matchup, the log,
  /// the battle's info, or asking before
  /// leaving.
  @ViewBuilder
  private var opened: some View {
    if fight.showsCard {
      UnitCardView(
        fight: fight, id: fight.card
      ) {
        fight.showsCard = false
      }
    } else if shown == .matchup {
      MatchupPanel(fight: fight) {
        fight.open()
        shown = nil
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
      Spacer(minLength: 0)
      TurnCard(
        fight: fight,
        most: most,
        leave: dismiss
      ) {
        bottom = $0
      }
    }
    .padding(.horizontal, 8)
    .padding(.bottom, 4)
  }

  /// The panels over the top: the turn
  /// order and the menu's button, which
  /// the arena keeps clear of, the menu
  /// hung under its button when it's
  /// open; then, over the arena,
  /// the unit picked (on the right) when
  /// the turn card has no picker, what
  /// the last tap showed, and a played
  /// action said (`Announcement`). Those
  /// don't count: as they came and went,
  /// the arena jumped (from 0.0.41).
  private var header: some View {
    VStack(
      alignment: .trailing, spacing: 6
    ) {
      row
      if !fight.picksInCard,
        let picked = fight.picked {
        PickedRow(
          fight: fight, unit: picked
        )
        .panel()
      }
      lines
      if let line = fight.announced {
        Announcement(line: line)
      }
    }
  }

  /// The top row: whose turn it is, the
  /// turn order and the menu's button,
  /// with the menu hung under it when
  /// it's open.
  private var row: some View {
    HStack(alignment: .top, spacing: 8) {
      // As wide as it needs: squeezed,
      // "Commander" wrapped a letter a
      // line and ran the boxes tall.
      TurnHead(fight: fight)
        .fixedSize(
          horizontal: true, vertical: false
        )
      HStack(spacing: 8) {
        order
        menuButton
      }
      .fixedSize(
        horizontal: false, vertical: true
      )
      .overlay(
        alignment: .bottomTrailing
      ) {
        opening
      }
    }
    .fixedSize(
      horizontal: false, vertical: true
    )
    .bottomEdge { top = $0 }
    .zIndex(1)
  }

  /// The menu when it's open, hung just
  /// under its button, over whatever is
  /// below (0.0.68's notes: under the
  /// whole top row, it moved as the box
  /// of whose turn it is grew and
  /// shrank). From a point at the
  /// row's bottom corner, as a guide
  /// moving its own bottom edge was
  /// ignored.
  @ViewBuilder
  private var opening: some View {
    if shown == .menu {
      Color.clear
        .frame(width: 0, height: 0)
        .overlay(alignment: .topTrailing) {
          menu.padding(.top, 6)
        }
    }
  }

  /// The turn order's box; none once the
  /// fight is over, the menu's button
  /// kept to the right (0.0.60's notes).
  @ViewBuilder
  private var order: some View {
    if fight.outcome == nil {
      TurnRow(fight: fight).panel()
    } else {
      Spacer()
    }
  }

  /// The menu, under its button: the log,
  /// the battle's info, the zones on or
  /// off (from 0.0.47: beside the turn
  /// order), the speed (from 0.0.59, so
  /// it can change on the commander's
  /// turn too) and Leave. Each but the
  /// speed closes it.
  private var menu: some View {
    let zones: LocalizedStringKey =
      fight.showsZones
      ? "Hide zones" : "Show zones"
    return VStack(
      alignment: .leading, spacing: 14
    ) {
      Button(
        "Log",
        systemImage: "list.bullet.rectangle"
      ) {
        shown = .log
      }
      Button(
        "Battle info",
        systemImage: "info.circle"
      ) {
        shown = .info
      }
      Button(zones, systemImage: "scope") {
        fight.showsZones.toggle()
        shown = nil
      }
      .testID("zones")
      speed
      Button(
        "Leave",
        systemImage: "door.left.hand.open"
      ) {
        if fight.asksToLeave {
          shown = .leave
        } else {
          dismiss()
        }
      }
      .testID("leave")
    }
    .buttonStyle(.borderless)
    .labelStyle(.column)
    .fixedSize()
    .panel()
  }

  /// The menu's speed: a tap moves on to
  /// the next.
  private var speed: some View {
    Button {
      fight.faster()
    } label: {
      Label(
        fight.settings.speed.title,
        systemImage: "speedometer"
      )
    }
    .testID("menu-speed")
  }

  /// The menu's button, a panel as tall
  /// as the turn order's (from 0.0.48: a
  /// smaller circle beside it; from
  /// 0.0.58, not the box of whose turn
  /// it is).
  private var menuButton: some View {
    Button {
      shown = shown == .menu
        ? nil : .menu
    } label: {
      Label(
        "Menu",
        systemImage: "line.3.horizontal"
      )
      .labelStyle(.iconOnly)
      .font(.title3)
      .foregroundStyle(Look.gold)
      .frame(minHeight: seat)
      .frame(maxHeight: .infinity)
      .panel()
    }
    .buttonStyle(.plain)
    .testID("menu")
  }

  /// What the last tap showed, in a panel
  /// when there's any. The newest log
  /// line no longer shows here (from
  /// 0.0.42: it took up the screen; the
  /// log has it).
  @ViewBuilder
  private var lines: some View {
    if let note = fight.note {
      Text(note)
        .font(.caption)
        .testID("note")
        .panel()
        .fullWidth(.leading)
    }
  }
}
