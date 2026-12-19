import SwiftUI
import UIKit

@main
struct NovarenaApp: App {
  private let launch: AppLaunch
  @State private var music = MenuSound()
  @Environment(\.scenePhase)
  private var phase
  @AppStorage private var enabled: Bool

  init() {
    let info = ProcessInfo.processInfo
    launch = AppLaunch(
      arguments: info.arguments
    )
    _enabled = AppStorage(
      wrappedValue: true,
      "menuMusic",
      store: launch.defaults
    )
    if launch.isUITesting {
      // No UIKit animations (screen pushes,
      // sheets, menus), so UI tests never
      // act on a screen still sliding in.
      UIView.setAnimationsEnabled(false)
    }
  }

  private var playing: Bool {
    launch.screen == .title
      && enabled && !music.battle
      && phase == .active
  }

  var body: some Scene {
    WindowGroup {
      ScreenHost(
        screen: launch.screen,
        defaults: launch.defaults,
        jumpable: launch.jumpable,
        overHome: launch.overHome
      )
      .environment(
        \.soundtrack, music
      )
      .onChange(of: playing, initial: true) {
        music.play(playing)
      }
      .environment(
        \.arenaProbe, launch.isUITesting
      )
      .environment(
        \.stillBlink, launch.isUITesting
      )
    }
  }
}
