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
      BattleInfoView(
        battle: Fight(stage: .fen).battle
      )
    case .battleLog:
      LogView(fight: Fight(stage: .middle))
    case .picker:
      PickerView(defaults: defaults)
    default:
      if let card = Fight.Stage.card(
        screen
      ) {
        UnitCardView(
          fight: Fight(stage: card.stage),
          id: card.id
        )
      } else if let stage = Fight.Stage(
        screen: screen
      ) {
        BattleView(
          fight: Fight(stage: stage)
        )
      }
    }
  }

  /// A button for each screen, invisible
  /// and unlabelled, in two rows at the top
  /// leading corner (6 pt buttons took
  /// taps that didn't land). The shown
  /// screen's has the value "shown", so a
  /// test knows it changed.
  private var jumpStrip: some View {
    let all = ScreenID.allCases
    let half = (all.count + 1) / 2
    return VStack(spacing: 0) {
      jumpRow(all.prefix(half))
      jumpRow(all.dropFirst(half))
    }
  }

  /// A row of `screens`' hidden buttons.
  private func jumpRow(
    _ screens: ArraySlice<ScreenID>
  ) -> some View {
    HStack(spacing: 0) {
      ForEach(screens, id: \.self) {
        jump(to: $0)
      }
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
        .frame(width: 20, height: 20)
        .contentShape(.rect)
    }
    .testID("show-\(target.rawValue)")
    .accessibilityValue(
      Text(verbatim: shown ? "shown" : "")
    )
  }
}
