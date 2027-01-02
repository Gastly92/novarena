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
/// shown there. `Sendable` is declared
/// here, in its own file, as Swift needs
/// for screen jumps (`Jumpable`, in
/// `ScreenID+Jumps.swift`).
enum ScreenID: String, CaseIterable,
  Sendable {
  case home, title
  case battle, battleMoving, battleAiming
  case battleShort
  case battlePlanned, battleActed
  case battleFinishing
  case battleMiddle, battleZones
  case battleEnd, battleInfo
  case battleHealing, battleExposed
  case battleFoes, battleLog
  case battleStriking
  case battleCard, battleCardExposed
  case battleCardOut, battleCardWard
  case battleCardHidden, battleCardStatus
  case battleApproaching
  case battleEdge
  case battleCommanding, battleWarded
  case battleDodging, battleCountering
  case battleWalls, battleBreaking
  case battleFen, battleFocus
  case battleBlasting, battleBreath
  case battleRamparts, battleOrdering
  case battleTowers
  case battleCrowded, battleOrder
  case battlePicking, battleReaching
  case battleTapped, battleFacing
  case battleLeaving, battleMenu
  case battleMatchup, battleReading
  case battleWatching
  case picker, settings
  case playground
}
