/// Which sample stage each battle screen
/// shows.
extension Fight.Stage {
  /// The stage battle screen `screen`
  /// shows; none for other screens.
  init?(screen: ScreenID) {
    let stages: [ScreenID: Self] = [
      .battle: .start,
      .battleMoving: .moving,
      .battleAiming: .aiming,
      .battleShort: .short,
      .battlePlanned: .planned,
      .battleActed: .acted,
      .battleMiddle: .middle,
      .battleZones: .zones,
      .battleEnd: .end,
      .battleHealing: .healing,
      .battleExposed: .exposed,
      .battleFoes: .foes,
      .battleLastStep: .lastStep,
      .battleApproaching: .approaching,
      .battleEdge: .edge,
      .battleCommanding: .commanding,
      .battleWarded: .warded,
      .battleDodging: .dodging,
      .battleCountering: .countering,
      .battleWalls: .walled,
      .battleBreaking: .breaking,
      .battleFen: .fen,
      .battleFocus: .focused,
      .battleRamparts: .ramparts,
      .battleTowers: .towers,
      .battleOrdering: .ordering,
      .battleCrowded: .crowded,
      .battleOrder: .order,
    ]
    guard let stage = stages[screen] else {
      return nil
    }
    self = stage
  }
}
