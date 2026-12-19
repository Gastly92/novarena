import SwiftUI

/// Shows one screen (`ScreenID`): where the
/// app starts, and each screen state UI and
/// snapshot tests open directly.
struct ScreenHost: View {
  @State private var screen: ScreenID
  /// Counts jumps, so jumping to the screen
  /// already shown builds it afresh too.
  @State private var jumps = 0
  /// Where settings are kept.
  let defaults: UserDefaults
  /// For UI tests: a strip of hidden
  /// buttons, one a screen, that show it
  /// afresh without relaunching the app
  /// (`App.show`, `LocalizationCheck`).
  let jumpable: Bool
  /// For UI tests: the screen pushed over
  /// the title, so leaving it goes back
  /// there (`AppLaunch.overHome`).
  let overHome: Bool
  /// Whether the screen is still pushed
  /// over the title.
  @State private var pushed: Bool
  /// Whether the hidden screen buttons
  /// are folded into one.
  @State private var folded = true

  init(
    screen: ScreenID,
    defaults: UserDefaults,
    jumpable: Bool = false,
    overHome: Bool = false
  ) {
    _screen = State(initialValue: screen)
    self.defaults = defaults
    self.jumpable = jumpable
    self.overHome = overHome
    _pushed = State(initialValue: overHome)
  }

  var body: some View {
    // Built afresh on each jump, so no
    // state carries over.
    NavigationStack { root }
      .id("\(screen.rawValue) \(jumps)")
      .preferredColorScheme(Look.scheme)
      .tint(Look.gold)
      .overlay(alignment: .topLeading) {
        if jumpable { jumpStrip }
      }
  }

  /// The stack's first screen: the
  /// screen's view, or the title with it
  /// pushed over (`overHome`).
  @ViewBuilder
  private var root: some View {
    if overHome {
      HomeView(defaults: defaults)
        .navigationDestination(
          isPresented: Binding(
            get: { pushed },
            set: { pushed = $0 }
          )
        ) { page }
    } else {
      page
    }
  }

  /// The screen's view.
  @ViewBuilder
  private var page: some View {
    switch screen {
    case .title:
      HomeView(
        defaults: defaults, title: true
      )
    case .home:
      HomeView(defaults: defaults)
    case .playground:
      PlaygroundView()
    case .settings:
      SettingsView(defaults: defaults)
    case .battleInfo:
      BattleView(
        fight: Fight(stage: .fen),
        shown: .info
      )
    case .battleLog:
      BattleView(
        fight: Fight(stage: .middle),
        shown: .log
      )
    case .battleLeaving:
      BattleView(
        fight: Fight(stage: .start),
        shown: .leave
      )
    case .battleMatchup:
      BattleView(
        fight: Fight(stage: .start)
          .onMatchup(),
        shown: .matchup
      )
    case .battleMenu:
      BattleView(
        fight: Fight(stage: .middle),
        shown: .menu
      )
    case .picker:
      PickerView(defaults: defaults)
    default:
      if let fight = Fight.withCard(screen) {
        BattleView(fight: fight)
      } else if let stage = Fight.Stage(
        screen: screen
      ) {
        BattleView(
          fight: Fight(stage: stage)
        )
      }
    }
  }

  /// In the top leading corner, a hidden
  /// button whose value is the screen
  /// shown, so a test knows it changed.
  /// It opens a button for each screen,
  /// invisible and unlabelled, in rows of
  /// 12 (6 pt buttons took taps that
  /// didn't land), which fold again once
  /// one is tapped: open, they covered
  /// the turn order, at the battle's top
  /// (from 0.0.47).
  @ViewBuilder
  private var jumpStrip: some View {
    if folded {
      Button {
        folded = false
      } label: {
        Color.clear
          .frame(width: 20, height: 20)
          .contentShape(.rect)
      }
      .testID("jumps")
      .accessibilityValue(
        Text(verbatim: screen.rawValue)
      )
    } else {
      let count = ScreenID.allCases.count
      VStack(spacing: 0) {
        ForEach(
          Array(
            stride(
              from: 0, to: count, by: 12
            )
          ),
          id: \.self
        ) {
          jumpRow(from: $0)
        }
      }
    }
  }

  /// A row of up to 12 screens' hidden
  /// buttons, from the screen at `start`.
  private func jumpRow(
    from start: Int
  ) -> some View {
    let screens = ScreenID.allCases
      .dropFirst(start)
      .prefix(12)
    return HStack(spacing: 0) {
      ForEach(screens, id: \.self) {
        jump(to: $0)
      }
    }
  }

  /// The hidden button that shows `target`.
  private func jump(
    to target: ScreenID
  ) -> some View {
    Button {
      screen = target
      jumps += 1
      folded = true
    } label: {
      Color.clear
        .frame(width: 20, height: 20)
        .contentShape(.rect)
    }
    .testID("show-\(target.rawValue)")
  }
}
