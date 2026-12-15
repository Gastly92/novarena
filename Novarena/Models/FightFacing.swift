import ArenaArt
import RuleSteward

/// Choosing which way to face as the
/// turn ends (D4): Wait asks, a tap in
/// the arena picks the spot, and Wait
/// again ends the turn.
extension Fight {
  /// Which way `unit` faces in the arena:
  /// the unit on turn, while Wait
  /// chooses, as it would end its turn
  /// (toward the spot tapped, else the
  /// nearest foe, from where its planned
  /// move leaves it); else as it stands.
  func heading(
    of unit: BattleUnit
  ) -> Point {
    guard facing, unit.id == actor?.id
    else { return unit.facing }
    var after = battle
    try? after.act(Turn(
      before: ghost, face: faced
    ))
    return after.units[unit.id].facing
  }

  /// The same battle, from the start: a
  /// foe first begins at once.
  func restart() {
    motion = BattleMotion()
    battle = start
    forgetPan()
    aimed = nil
    aimMoved = false
    lastTarget = nil
    chosen = nil
    ghost = nil
    moving = false
    showsSkills = false
    facing = false
    faced = nil
    note = nil
    steps = []
    shown = []
    foesGo()
  }
}
