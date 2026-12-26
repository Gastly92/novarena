import ArenaArt
import RuleSteward

/// Choosing which way to face as the
/// turn ends (D4): Wait asks, a tap in
/// the arena picks the spot, and Wait
/// again ends the turn.
extension Fight {
  /// Which way `unit` faces in the arena:
  /// the unit on turn, while Wait
  /// chooses and with no move planned,
  /// as it would end its turn (toward
  /// the spot tapped, else the nearest
  /// foe); else as it stands. With a
  /// move planned, the planned spot
  /// shows the way it would end facing
  /// (`ending(of:)`), not the unit (0.0.55's
  /// notes: worked out from the move's
  /// end but drawn on the unit, a tap
  /// between the two turned it back).
  func heading(
    of unit: BattleUnit
  ) -> Point {
    guard facing, ghost == nil,
      unit.id == actor?.id
    else { return unit.facing }
    return ending(of: unit)
  }

  /// Which way `actor`, on turn, would
  /// face as its turn ends: walking the
  /// planned move, toward the spot
  /// tapped while Wait chooses, else the
  /// nearest foe from there.
  func ending(
    of actor: BattleUnit
  ) -> Point {
    var after = battle
    try? after.act(Turn(
      before: ghost, face: faced
    ))
    return after.units[actor.id].facing
  }

  /// The same battle, from the start,
  /// playing on (not paused): a foe first
  /// begins at once.
  func restart() {
    motion = BattleMotion()
    motion.fast = settings.speed == .fast
    rewind()
    forgetPan()
    moving = false
    showsSkills = false
    facing = false
    faced = nil
    note = nil
    steps = []
    shown = []
    paused = false
    foesGo()
  }
}
