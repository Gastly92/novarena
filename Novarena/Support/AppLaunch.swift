import Foundation

/// What the app does at launch: read the
/// launch arguments and set UI tests up.
/// Kept out of the `App` so it can be unit
/// tested.
struct AppLaunch {
  /// The UserDefaults suite UI tests use, so
  /// every run starts clean.
  static let testSuite = "uiTesting"

  let isUITesting: Bool
  /// The screen to start on: title, or in UI
  /// tests the one given with
  /// `-showScreen <id>`.
  let screen: ScreenID
  /// In UI tests, with `-screenJumps`:
  /// hidden buttons show any screen without
  /// relaunching (`ScreenHost`).
  let jumpable: Bool
  /// In UI tests, with `-overHome`: the
  /// screen is pushed over the title, so
  /// leaving it has somewhere to go back
  /// to (`ScreenHost`).
  let overHome: Bool
  /// Where settings are kept: the phone's,
  /// or in UI tests an emptied suite
  /// (with `-byHand`, auto battle off).
  let defaults: UserDefaults

  init(arguments args: [String]) {
    let testing = args.contains("-uiTesting")
    isUITesting = testing
    let id = args
      .drop { $0 != "-showScreen" }
      .dropFirst()
      .first
    let shown = testing
      ? id.flatMap(ScreenID.init(rawValue:))
      : nil
    screen = shown
      ?? (testing ? .home : .title)
    jumpable = testing
      && args.contains("-screenJumps")
    overHome = testing
      && args.contains("-overHome")
    defaults = testing
      ? Self.clean(Self.testSuite)
      : .standard
    if testing, args.contains("-byHand") {
      defaults.set(
        false, forKey: Settings.autoKey
      )
    }
  }

  /// Empties UI tests' settings, as a
  /// launch does, so a jump
  /// (`ScreenHost`) shows its screen as
  /// a fresh launch on it would (one
  /// without `-byHand`: `App.show` and
  /// the localization check pass none).
  static func reset(
    _ defaults: UserDefaults
  ) {
    defaults.removePersistentDomain(
      forName: testSuite
    )
  }

  /// The suite `name`, emptied.
  static func clean(
    _ name: String
  ) -> UserDefaults {
    let clean = UserDefaults(
      suiteName: name
    ) ?? .standard
    clean.removePersistentDomain(
      forName: name
    )
    return clean
  }
}
