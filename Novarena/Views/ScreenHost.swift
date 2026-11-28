import RuleSteward
import SwiftUI

/// Shows one screen (`ScreenID`): where the
/// app starts, and each screen state UI and
/// snapshot tests open directly.
struct ScreenHost: View {
  @State private var screen: ScreenID
  /// Where settings are kept.
  let defaults: UserDefaults
  /// For the UI tests' localization check:
  /// a hidden button that shows the next
  /// screen, so one launch checks them all.
  let steps: Bool

  init(
    screen: ScreenID,
    defaults: UserDefaults,
    steps: Bool = false
  ) {
    _screen = State(initialValue: screen)
    self.defaults = defaults
    self.steps = steps
  }

  var body: some View {
    // A fresh view for each screen, so no
    // state carries over from the last.
    NavigationStack { page }
      .id(screen)
      .overlay(alignment: .topLeading) {
        if steps { stepper }
      }
  }

  /// The screen's view.
  @ViewBuilder
  private var page: some View {
    switch screen {
    case .home:
      HomeView(defaults: defaults)
    case .settings:
      SettingsView(defaults: defaults)
    case .battleInfo:
      BattleInfoView(battle: middle)
    case .battleFallen:
      BattleView(
        fight: Fight(stage: .end),
        showsFallen: true
      )
    case .picker:
      PickerView(defaults: defaults)
    default:
      if let stage = Fight.Stage(
        screen: screen
      ) {
        BattleView(
          fight: Fight(stage: stage)
        )
      }
    }
  }

  /// Shows the next screen. Invisible, with
  /// no label; its value names the screen
  /// shown, so the check knows it changed.
  private var stepper: some View {
    Button {
      screen = screen.next
    } label: {
      Color.clear
        .frame(width: 44, height: 44)
        .contentShape(.rect)
    }
    .testID("next-screen")
    .accessibilityValue(
      Text(verbatim: screen.rawValue)
    )
  }

  /// The sample battle six turns in.
  private var middle: Battle {
    Fight(stage: .middle).battle
  }
}
