import RuleSteward

/// The turn card's commands, a short tree:
/// Move, Skills, Wait and Status at the
/// top; Skills opens the skills (and a
/// skill's plan), Move the move; Back goes
/// up a level.
extension Fight {
  /// Where the turn card is in the tree.
  enum Level: Equatable {
    /// Move, Skills, Wait, Status.
    case commands
    /// The skills, and the plan once one
    /// is picked.
    case skills
    /// The move: commit or undo it.
    case move
    /// Wait: which way to face as the
    /// turn ends (D4).
    case face
  }

  /// The turn card's level: the facing
  /// while Wait chooses it, the move
  /// while it's open, the skills while
  /// they're open or one is picked, else
  /// the commands.
  var level: Level {
    if facing {
      return .face
    }
    if moving {
      return .move
    }
    return showsSkills || chosen != nil
      ? .skills : .commands
  }

  /// Whether the arena holds still as the
  /// panels over it change: while the
  /// move or the skills are open, or on
  /// the commander's turn, so it doesn't
  /// jump as they grow and shrink
  /// (`ArenaCamera.Anchor`; from 0.0.45:
  /// the button to give an order showing
  /// moved it).
  var holdsArena: Bool {
    isCommanding || level != .commands
  }

  /// Up a level: a skill's Info closes,
  /// back to the list as it was (from
  /// 0.0.54); the move closes (a move
  /// planned stays planned); the skills
  /// close, the skill picked unpicked and
  /// its plan cancelled (a walk it
  /// planned forgotten, a move planned by
  /// hand kept, as Cancel does); Wait's
  /// facing closes, the spot tapped
  /// forgotten.
  func back() {
    if skillInfo != nil {
      skillInfo = nil
      return
    }
    if facing {
      facing = false
      faced = nil
      return
    }
    if moving {
      moving = false
      return
    }
    cancel()
    if let chosen {
      choose(chosen)
    }
    showsSkills = false
  }

  /// The unit last picked (in the arena
  /// or the turn order), the one on turn
  /// too (from 0.0.47: Grace couldn't
  /// pick Maren herself): the card names
  /// it, with Status for its card.
  var picked: BattleUnit? {
    inspected.map { battle.units[$0] }
  }

  /// The unit picked, when it isn't the
  /// one on turn: the move walks toward
  /// it.
  var approached: BattleUnit? {
    picked.flatMap {
      $0.id == ringed ? nil : $0
    }
  }

  /// Opens the card of the unit on turn
  /// (Status), keeping the unit picked.
  func status() {
    if let actor {
      carded = actor.id
      showsCard = true
    }
  }
}
