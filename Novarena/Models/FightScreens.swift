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
      .battlePicking: .picking,
      .battleReaching: .reaching,
      .battleTapped: .tapped,
    ]
    guard let stage = stages[screen] else {
      return nil
    }
    self = stage
  }
}

/// Which unit's card each card screen
/// shows, at which stage.
extension Fight.Stage {
  /// The stage and unit card screen
  /// `screen` shows: the strike planned
  /// on Ashka, Oswin exposed or knocked
  /// out, or Gerald warded; none for
  /// other screens.
  static func card(
    _ screen: ScreenID
  ) -> (stage: Self, id: Int)? {
    switch screen {
    case .battleCard:
      (.planned, 2)
    case .battleCardExposed:
      (.exposed, 1)
    case .battleCardOut:
      (.end, 1)
    case .battleCardWard:
      (.warded, 0)
    default:
      nil
    }
  }
}

/// The fights card screens show.
extension Fight {
  /// Card screen `screen`'s fight: its
  /// stage, with its unit's card open;
  /// none for other screens.
  static func withCard(
    _ screen: ScreenID
  ) -> Fight? {
    guard let card = Stage.card(screen)
    else {
      return nil
    }
    let fight = Fight(stage: card.stage)
    fight.inspect(card.id)
    return fight
  }
}

/// How the picker's stages are set up.
extension Fight.Stage {
  /// The picker's stages: the skills
  /// open and the nearest unit picked; or
  /// the move open and Ashka picked.
  @MainActor
  func picker(_ fight: Fight) {
    guard self == .reaching else {
      fight.showsSkills = true
      fight.step(1)
      return
    }
    fight.moving = true
    fight.pick(2)
  }
}
