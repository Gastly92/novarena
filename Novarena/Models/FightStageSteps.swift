import RuleSteward

/// The steps some stages of the sample
/// battle take for their screens
/// (`setUp`).
extension Fight.Stage {
  /// The commander's stages: Gerald
  /// warded on its first turn; or its
  /// second turn, after Gerald's walk
  /// east, the foes' turns and Oswin's
  /// (his shield worn by the comet),
  /// there Restore picked and aimed at
  /// Oswin.
  @MainActor
  func commander(_ fight: Fight) {
    guard self != .warded else {
      fight.endTurn()
      fight.command(.ward(0))
      return
    }
    fight.place(Point(x: 750, y: 200))
    fight.endTurn()
    fight.command(.pass)
    fight.skip()
    fight.endTurn()
    if self == .ordering {
      fight.pick(.restore)
      fight.select(1)
    }
  }

  /// The breaking stage: beside the top
  /// left pillar, Holy Blade aimed at it.
  @MainActor
  func breaking(_ fight: Fight) {
    fight.place(Point(x: 505, y: 200))
    fight.choose(2)
    let pillar = fight.battle.target(wall: 0)
    fight.target(pillar)
  }

  /// The blasting stage: Falling Star
  /// picked, aimed at the empty reeds.
  @MainActor
  func blasting(_ fight: Fight) {
    fight.choose(1)
    fight.aim(spot: Point(x: 565, y: 400))
  }

  /// The reactions' stages: after
  /// Gerald's turn, Isolde's.
  @MainActor
  func reactions(_ fight: Fight) {
    fight.endTurn()
    guard self == .dodging else {
      fight.endTurn()
      fight.advance()
      return
    }
    fight.place(Point(x: 840, y: 340))
    fight.choose(3)
  }

  /// The foes' stages: Gerald's turn
  /// ended, Rosie's move shown; striking,
  /// her comet after it.
  @MainActor
  func foes(_ fight: Fight) {
    fight.endTurn()
    fight.advance()
    if self == .striking {
      fight.advance()
    }
  }
}
