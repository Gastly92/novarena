import RuleSteward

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
      .battleFinishing: .finishing,
      .battleMiddle: .middle,
      .battleZones: .zones,
      .battleEnd: .end,
      .battleHealing: .healing,
      .battleExposed: .exposed,
      .battleFoes: .foes,
      .battleStriking: .striking,
      .battleApproaching: .approaching,
      .battleEdge: .edge,
      .battleCommanding: .commanding,
      .battleWarded: .warded,
      .battleDodging: .dodging,
      .battleCountering: .countering,
      .battleWalls: .walled,
      .battleBreaking: .breaking,
      .battleFen: .fen,
      .battleBlasting: .blasting,
      .battleBreath: .breathing,
      .battleFocus: .focused,
      .battleRamparts: .ramparts,
      .battleTowers: .towers,
      .battleOrdering: .ordering,
      .battleCrowded: .crowded,
      .battleOrder: .order,
      .battlePicking: .picking,
      .battleReaching: .reaching,
      .battleTapped: .tapped,
      .battleFacing: .facing,
      .battleReading: .reading,
      .battleWatching: .watching,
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
  /// on Rosie, Oswin exposed, Rosie
  /// knocked out, Gerald warded, Gerald
  /// shocked, or Kestrel-9 with
  /// only its outer layer shown (the
  /// others not seen yet); none for other
  /// screens.
  static func card(
    _ screen: ScreenID
  ) -> (stage: Self, id: Int)? {
    switch screen {
    case .battleCard:
      (.planned, 2)
    case .battleCardExposed:
      (.exposed, 1)
    case .battleCardOut:
      (.end, 2)
    case .battleCardWard:
      (.warded, 0)
    case .battleCardHidden:
      (.short, 3)
    case .battleCardStatus:
      (.planned, 0)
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
  /// Holy Blade planned on Rosie with the
  /// picker, then the walk undone: out of
  /// reach, Get in reach on.
  @MainActor
  func picker(_ fight: Fight) {
    guard self == .reaching else {
      fight.showsSkills = true
      fight.step(1)
      return
    }
    fight.choose(0)
    fight.pick(2)
    fight.undo()
  }
}

/// The stages with a strike on Rosie.
extension Fight.Stage {
  /// Holy Blade, then Hilt of Dawn, used
  /// on Rosie from the planned spot
  /// (acted); or Judgement Thrust used on
  /// her from a spot beside her, then
  /// Hilt of Dawn aimed, Rosie picked
  /// (finishing).
  @MainActor
  func blade(_ fight: Fight) {
    let acted = self == .acted
    fight.place(
      acted
        ? Point(x: 820, y: 250)
        : Point(x: 949, y: 240)
    )
    fight.choose(acted ? 0 : 1)
    fight.target(2)
    fight.use()
    fight.choose(2)
    fight.target(2)
    if acted {
      fight.use()
    } else {
      fight.select(2)
    }
  }
}
