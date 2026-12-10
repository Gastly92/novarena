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
      .preferredColorScheme(Look.scheme)
      .tint(Look.gold)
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

  /// A button for each screen, invisible
  /// and unlabelled, in rows of 12 at the
  /// top leading corner (6 pt buttons took
  /// taps that didn't land). They cover
  /// the battle's top bar on the left
  /// (Leave, the target picker), so tests
  /// that tap those launch afresh. The
  /// shown screen's has the value
  /// "shown", so a test knows it changed.
  private var jumpStrip: some View {
    let all = ScreenID.allCases
    let starts = stride(
      from: 0, to: all.count, by: 12
    )
    return VStack(spacing: 0) {
      ForEach(Array(starts), id: \.self) {
        jumpRow(all.dropFirst($0).prefix(12))
      }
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
