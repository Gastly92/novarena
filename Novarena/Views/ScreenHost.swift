import RuleSteward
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

  init(
    screen: ScreenID,
    defaults: UserDefaults,
    jumpable: Bool = false
  ) {
    _screen = State(initialValue: screen)
    self.defaults = defaults
    self.jumpable = jumpable
  }

  var body: some View {
    // Built afresh on each jump, so no
    // state carries over.
    NavigationStack { page }
      .id("\(screen.rawValue) \(jumps)")
      .overlay(alignment: .topLeading) {
        if jumpable { jumpStrip }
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

  /// A button for each screen, invisible
  /// and unlabelled, in a thin strip at the
  /// top. The shown screen's has the value
  /// "shown", so a test knows it changed.
  private var jumpStrip: some View {
    HStack(spacing: 0) {
      ForEach(
        ScreenID.allCases, id: \.self
      ) { jump(to: $0) }
    }
  }

  /// The hidden button that shows `target`.
  private func jump(
    to target: ScreenID
  ) -> some View {
    let shown = target == screen
    return Button {
      screen = target
      jumps += 1
    } label: {
      Color.clear
        .frame(width: 6, height: 6)
        .contentShape(.rect)
    }
    .testID("show-\(target.rawValue)")
    .accessibilityValue(
      Text(verbatim: shown ? "shown" : "")
    )
  }

  /// The sample battle six turns in.
  private var middle: Battle {
    Fight(stage: .middle).battle
  }
}
