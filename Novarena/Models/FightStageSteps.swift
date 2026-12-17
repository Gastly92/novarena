import RuleSteward

/// The steps some stages of the sample
/// battle take for their screens
/// (`setUp`).
extension Fight.Stage {
  /// The commander's stages: its second
  /// turn, two rounds on (Oswin worn),
  /// there Restore picked and aimed at
  /// Oswin; or Gerald warded on its
  /// first.
  @MainActor
  func commander(_ fight: Fight) {
    fight.endTurn()
    guard self != .warded else {
      fight.command(.ward(0))
      return
    }
    fight.command(.pass)
    for _ in 0..<2 {
      fight.skip()
      fight.endTurn()
    }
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

  /// The foes' stage: Gerald's turn
  /// ended, Ashka's move shown.
  @MainActor
  func foes(_ fight: Fight) {
    fight.endTurn()
    fight.advance()
  }
}
