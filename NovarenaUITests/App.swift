import XCTest

/// The app under test.
typealias App = XCUIApplication

extension XCUIApplication {
  /// US English and UTC, whatever the
  /// simulator is set to, so dates and
  /// numbers read the same on every runner
  /// (the scheme sets the same for unit and
  /// snapshot tests in `project.yml`).
  static let fixedRegion = [
    "-AppleLanguages", "(en)",
    "-AppleLocale", "en_US",
  ]

  /// Launches the app for a UI test with
  /// `-uiTesting` (the app turns off
  /// animations).
  @MainActor
  static func start(
    arguments: [String] = []
  ) -> XCUIApplication {
    let app = XCUIApplication()
    app.launchArguments = ["-uiTesting"]
      + fixedRegion + arguments
    app.launchEnvironment["TZ"] = "UTC"
    // This launch replaces the app `show`
    // jumps within.
    jumping = nil
    app.launch()
    return app
  }

  /// The launch argument that gives the app
  /// its hidden screen buttons
  /// (`ScreenHost`).
  static let jumps = ["-screenJumps"]

  /// The hidden button that shows `screen`.
  static func jumpID(
    _ screen: ScreenID
  ) -> String {
    "show-\(screen.rawValue)"
  }

  /// The app launched by `show`, which
  /// later `show`s jump within.
  @MainActor
  private static var jumping: App?

  /// Shows `screen` built afresh: with its
  /// hidden button in the app an earlier
  /// `show` launched (a launch takes 10-15
  /// s on CI's busy runners, and the
  /// restarts now and then failed, "Failed
  /// to terminate"), or in a new launch
  /// when there's none, or the button can't
  /// be tapped (a sheet left open, a
  /// crash).
  @MainActor
  static func show(
    _ screen: ScreenID
  ) -> XCUIApplication {
    if let app = jumping,
      app.jump(to: screen),
      app.shows(screen) {
      return app
    }
    let app = start(
      screen: screen,
      arguments: jumps
    )
    jumping = app
    return app
  }

  /// Launches straight into one screen
  /// (`-showScreen <id>`; see the app's
  /// `ScreenID` and `ScreenHost`).
  @MainActor
  static func start(
    screen: ScreenID,
    arguments: [String] = []
  ) -> XCUIApplication {
    let show = [
      "-showScreen", screen.rawValue,
    ]
    return start(arguments: show + arguments)
  }

  /// Taps `screen`'s hidden button, once
  /// the one they fold into opens them
  /// (`jumps`); false if it can't be
  /// tapped (a crash).
  @MainActor
  func jump(to screen: ScreenID) -> Bool {
    let open = buttons["jumps"]
    guard open.exists, open.isHittable
    else { return false }
    open.tap()
    let jump = buttons[Self.jumpID(screen)]
    guard jump.exists, jump.isHittable
    else { return false }
    jump.tap()
    return true
  }

  /// Whether the app shows `screen`: the
  /// hidden button (`jumps`) says so.
  @MainActor
  func shows(_ screen: ScreenID) -> Bool {
    let match = NSPredicate(
      format: "identifier == 'jumps' AND "
        + "value == %@",
      screen.rawValue
    )
    return buttons.matching(match)
      .firstMatch
      .appears(within: 5)
  }

  /// A static text, by label or identifier.
  @MainActor
  func text(_ id: String) -> XCUIElement {
    staticTexts[id]
  }

  /// The turn order's portrait of the
  /// first unit named `name`, moving the
  /// row along with More until it shows.
  @MainActor
  func portrait(
    _ name: String
  ) -> XCUIElement {
    let match = NSPredicate(
      format: "identifier BEGINSWITH "
        + "'data-order-' AND label == %@",
      name
    )
    let seat = staticTexts.matching(match)
      .firstMatch
    let more = buttons["order-more"]
    while !seat.exists, more.exists {
      more.tap()
    }
    return seat
  }
}

extension XCUIElement {
  /// Waits up to `seconds` for the element
  /// to exist.
  @MainActor
  func appears(
    within seconds: TimeInterval = 5
  ) -> Bool {
    waitForExistence(timeout: seconds)
  }
}
