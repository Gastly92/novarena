import RuleSteward
import SwiftUI

/// A battle: the arena filling the
/// screen, the turn order over its top
/// and the turn card over its foot
/// (`TurnCard`), the arena's camera
/// keeping the unit on turn in what they
/// leave clear. The log, a unit's card
/// and the battle's info open as sheets.
/// Text from the rules isn't translated
/// yet, so it carries a `data-`
/// identifier.
struct BattleView: View {
  @State private var fight: Fight
  /// Whether the battle info sheet is up.
  @State private var showsInfo = false
  /// Whether the log is up.
  @State private var showsLog = false
  /// The turn order's height, and the
  /// turn card's, over the arena.
  @State private var top = 0.0
  @State private var bottom = 0.0

  init(fight: Fight) {
    _fight = State(initialValue: fight)
  }

  var body: some View {
    GeometryReader { space in
      ArenaView(
        fight: fight,
        clear: (top: top, bottom: bottom)
      )
      .overlay(alignment: .top) {
        header
          .onGeometryChange(
            for: Double.self
          ) {
            $0.size.height
          } action: {
            top = $0
          }
      }
      .overlay(alignment: .bottom) {
        card(space.size.height / 2)
      }
    }
    .background(
      Color(.systemGroupedBackground)
    )
    .navigationTitle("Battle")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { tools }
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

  /// The log and the battle's info.
  @ToolbarContentBuilder
  private var tools: some ToolbarContent {
    ToolbarItemGroup {
      Button(
        "Log",
        systemImage: "list.bullet.rectangle"
      ) {
        showsLog = true
      }
      Button(
        "Battle info",
        systemImage: "info.circle"
      ) {
        showsInfo = true
      }
    }
  }

  /// The turn order, with the zones'
  /// toggle.
  private var header: some View {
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
    .padding(.horizontal)
    .padding(.vertical, 8)
    .background(.bar)
  }

  /// The turn card, at most `most` high:
  /// it scrolls when it won't fit, and is
  /// only as high as it needs below that.
  private func card(
    _ most: Double
  ) -> some View {
    ViewThatFits(in: .vertical) {
      framed(TurnCard(fight: fight))
      framed(ScrollView {
        TurnCard(fight: fight)
      })
    }
    .frame(
      maxHeight: most, alignment: .bottom
    )
    .padding(.horizontal, 8)
    .padding(.bottom, 8)
  }

  /// `content` on the card's background,
  /// its height measured (`bottom`).
  private func framed(
    _ content: some View
  ) -> some View {
    content
      .background(
        .regularMaterial,
        in: .rect(cornerRadius: 16)
      )
      .onGeometryChange(for: Double.self) {
        $0.size.height + 8
      } action: {
        bottom = $0
      }
  }
}
