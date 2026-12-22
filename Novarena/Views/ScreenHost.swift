import ScreenJumps
import SwiftUI

/// Shows one screen (`ScreenID`): where the
/// app starts, and each screen state UI and
/// snapshot tests open directly.
struct ScreenHost: View {
  @State private var screen: ScreenID
  /// Where settings are kept.
  let defaults: UserDefaults
  /// For UI tests: hidden buttons, one a
  /// screen, that show it afresh without
  /// relaunching the app (`screenJumps`,
  /// from the template's package).
  let jumpable: Bool
  /// For UI tests: the screen pushed over
  /// the title, so leaving it goes back
  /// there (`AppLaunch.overHome`).
  let overHome: Bool
  /// Whether the screen is still pushed
  /// over the title.
  @State private var pushed: Bool
  /// The jumps so far. The body reads it,
  /// so each jump runs it again and
  /// builds the screen's fight anew: a
  /// jump to the screen already shown
  /// changes nothing else here, and the
  /// old fight came back as it was left
  /// (the skills still open).
  @State private var jumps = 0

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
    // Built afresh on each jump, with
    // settings emptied as at launch, so
    // no state carries over.
    NavigationStack { root }
      .id(jumps)
      .screenJumps(
        jumpable,
        screen: $screen
      ) { _ in
        AppLaunch.reset(defaults)
        jumps += 1
      }
      .preferredColorScheme(Look.scheme)
      .tint(Look.gold)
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
}
