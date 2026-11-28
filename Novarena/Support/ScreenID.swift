/// Every screen (and screen state) in the
/// app. UI tests open each one directly with
/// `-uiTesting -showScreen <rawValue>` and
/// run the localization check on all of
/// them; snapshot tests show each one.
/// `ScreenHost` shows each case.
///
/// Also compiled into the UI test target
/// (see `project.yml`), so the tests always
/// loop over the full list. Adding a screen:
/// add a case here and show it in
/// `ScreenHost`; CI (`check-screens.sh`)
/// fails if a view in `Views/Screens/` isn't
/// shown there.
enum ScreenID: String, CaseIterable {
  case home
  case battle, battleMoving, battleAiming
  case battlePlanned, battleActed
  case battleMiddle, battleZones
  case battleEnd, battleInfo
  case battleHealing, battleExposed
  case battleFallen, battleFoes
  case battleLastStep, battleApproaching
  case battleEdge, battleCircling
  case battleCommanding, battleWarded
  case battleDodging, battleCountering
  case picker, settings

  /// The screen after this one in the list
  /// (after the last, the first): the
  /// localization check steps through them
  /// all in one launch.
  var next: Self {
    let all = Self.allCases
    let index = all.firstIndex(of: self) ?? 0
    return all[(index + 1) % all.count]
  }
}
