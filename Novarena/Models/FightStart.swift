import RuleSteward

/// Fights to start: a sample stage, or a
/// battle between two sides.
extension Fight {
  /// The sample battle at `stage`.
  convenience init(
    stage: Stage = .start
  ) {
    self.init(
      stage.battle,
      settings: stage.settings
    )
    play(stage.turns)
    stage.setUp(self)
  }

  /// A battle between `party` and `foes`
  /// in `arena`, the party with a
  /// commander, the foes choosing by
  /// `mind`. If a foe goes first, its turn
  /// begins at once (`foesGo()`).
  convenience init(
    party: [Unit],
    foes: [Unit],
    arena: Arena = .open,
    mind: Mind = .tactical,
    settings: Settings = Settings()
  ) {
    self.init(
      Battle(
        party: party,
        foes: foes,
        arena: arena,
        commander: .party
      ),
      settings: settings,
      mind: mind
    )
    foesGo()
  }
}
