import ArenaArt
import Foundation
import Observation
import RuleSteward

/// A battle on screen, a step at a time.
/// On the party's turn the player plans a
/// move (dragging a ghost, which can be
/// moved and undone freely),
/// commits it, picks a skill and a foe in
/// reach, and ends the turn; acting or
/// ending the turn commits a planned move.
/// Foes take the choice of their mind
/// (`Battle.choice(by:)`), played a step
/// at a time (`advance()`), until it's the
/// party's turn again.
@MainActor
@Observable
final class Fight {
  private(set) var motion = BattleMotion()
  private(set) var battle: Battle {
    didSet {
      follow()
      noteTurn()
    }
  }
  /// The battle as it began, to fight
  /// again.
  private let start: Battle
  /// How the player likes it to play.
  let settings: Settings
  /// How the foes choose their turns.
  let mind: Mind
  /// The skill picked for the unit on
  /// turn, waiting for a target.
  private(set) var chosen: Int?
  /// Where the unit on turn plans to move,
  /// until it's committed.
  private(set) var ghost: Point?
  /// The skill planned on a unit, from the
  /// planned spot, until it's used
  /// (`use()`).
  private(set) var aimed: Action?
  /// Whether aiming moved the planned
  /// spot (walking into reach), and where
  /// it was before, so cancelling puts it
  /// back.
  private var aimMoved = false
  private var handGhost: Point?
  /// The unit the last skill this turn
  /// was used on, aimed at again by the
  /// next skill picked, if it can be (a
  /// bonus action, then the main one).
  private(set) var lastTarget: Int?
  /// Where the unit on turn stood as its
  /// turn began, so the picker's order
  /// (nearest first) holds still while it
  /// moves; and which turn that was (the
  /// unit, and when its turn falls: the
  /// battle's tick moves only once the
  /// turn's first step is taken).
  private(set) var turnFrom: Point?
  private(set) var turnKey: [Int]?
  /// The order picked on the commander's
  /// turn, and the ally it's aimed at
  /// (`FightOrders.swift`).
  var ordered: OrderKind?
  var orderTarget: Int?
  /// Whether Move is on: taps plan a walk
  /// only then (off at a turn's start, so
  /// a stray tap never plans one), and
  /// drags too while no skill is picked.
  var moving = false
  /// Whether the turn card shows the
  /// skills (a skill picked does too).
  var showsSkills = false
  /// The first seat the turn order's row
  /// shows: More moves it along, in
  /// place (`TurnRow`).
  var orderFrom = 0
  /// The unit whose card the Status
  /// button opens: the last one picked
  /// (`select`) or inspected.
  var inspected: Int?
  /// Whether that unit's card is up.
  var showsCard = false
  /// The unit whose card is up when it
  /// isn't the one picked: the unit on
  /// turn's, from Status (`status()`), so
  /// the pick stays.
  var carded: Int?
  /// Where the arena was panned to by
  /// hand, and where the unit on turn
  /// stood then (`centre`).
  var panned: Point?
  var pannedFrom: Point?
  /// How close the arena is seen
  /// (`ArenaCamera.zoom`); a pinch
  /// changes it.
  var zoom = 1.0
  /// What a tap outside the move showed
  /// of what's there (`inspect`); none
  /// until one.
  var note: String?
  /// Whether zones are on: taps on units
  /// turn theirs on or off.
  var zoning = false
  /// What's left of the foe's turn being
  /// played, a step at a time.
  var steps: [Step] = []
  /// The log lines the last step added.
  var shown: [String] = []
  /// The units whose zones the arena
  /// shades: where each could hit next
  /// turn, as far as the party knows.
  var watched: Set<Int> = []

  /// `battle`, as it stands, played as
  /// `settings` say, the foes choosing by
  /// `mind`.
  init(
    _ battle: Battle,
    settings: Settings,
    mind: Mind = .basic
  ) {
    self.mind = mind
    start = battle
    self.battle = battle
    self.settings = settings
    noteTurn()
  }

  /// Notes where the unit on turn stands
  /// when a new turn is up (`turnFrom`),
  /// the commander's a turn of its own;
  /// each starts with nothing picked
  /// (from 0.0.44: the ally an order went
  /// to stayed picked, and letting it go
  /// moved the arena), and the camera on
  /// the unit on turn (from 0.0.48: a
  /// pan on the commander's turn stayed
  /// into the foe's).
  private func noteTurn() {
    let key = actor.map {
      [
        $0.id, $0.nextTurn,
        isCommanding ? 1 : 0,
      ]
    }
    guard key != turnKey else {
      return
    }
    turnKey = key
    turnFrom = actor?.place
    inspected = nil
    orderTarget = nil
    orderFrom = 0
    forgetPan()
  }

  /// Plays `turns` turns with the plain
  /// choices, then the foes' turns, up to
  /// the party's.
  func play(_ turns: Int) {
    battle.playPlainly(turns: turns)
    skip()
  }

  /// Picks a skill for the unit on turn;
  /// a plan for another skill goes, and
  /// it's aimed (`aim(at:)`) at its
  /// target (`target(for:)`): the unit
  /// picked, if it can be (from 0.0.42:
  /// picking the target first, no Use
  /// button came), else the unit the
  /// last skill this turn was used on.
  /// The skill already picked is
  /// unpicked (its plan too), so taps
  /// move again.
  func choose(_ ability: Int) {
    showsSkills = true
    guard chosen != ability else {
      chosen = nil
      aimed = nil
      return
    }
    chosen = ability
    if aimed?.ability != ability {
      aimed = nil
    }
    if aimed == nil,
      let unit = target(for: ability),
      canAim(at: unit) {
      aim(at: unit)
    }
  }

  /// Plans a move to `point`, or as far
  /// toward it as the unit on turn can go
  /// (to the edge of its range); its own
  /// spot (or nowhere to go, with no
  /// movement left) clears the plan.
  func place(_ point: Point) {
    guard !isFoesTurn, !isCommanding else {
      return
    }
    if point == actor?.place {
      ghost = nil
    } else if let spot = battle.reachable(
      toward: point
    ) {
      ghost = spot == actor?.place
        ? nil : spot
    }
  }

  /// Forgets the planned move.
  func undo() {
    ghost = nil
  }

  /// Walks the planned move, and the turn
  /// card goes back to its commands. It
  /// can't be undone after. The turn ends
  /// if that leaves nothing to do
  /// (`endIfDone`).
  func commit() {
    walk()
    moving = false
    endIfDone()
  }

  /// Walks the planned move.
  private func walk() {
    if let ghost {
      take(.move(ghost))
    }
    ghost = nil
  }

  /// Plans the picked skill on `target`,
  /// if it can be used on it, in reach or
  /// not (`reachSays` says which);
  /// `use()` carries it out once it
  /// reaches.
  func target(_ target: Int) {
    guard let chosen, canAim(at: target)
    else { return }
    aimed = Action(chosen, on: target)
  }

  /// Forgets the planned skill (the skill
  /// stays picked), and the move aiming
  /// planned to walk into reach: the plan
  /// goes back to how it was.
  func cancel() {
    if aimMoved {
      ghost = handGhost
    }
    aimMoved = false
    aimed = nil
  }

  /// Notes the planned spot before aiming
  /// moves it (`aim(at:)`), for `cancel()`.
  func aimMoves() {
    if !aimMoved {
      handGhost = ghost
    }
    aimMoved = true
  }

  /// Carries out the plan (`carryOut()`);
  /// the skills close if none can be used
  /// any more (from 0.0.45: they stayed,
  /// all greyed out); then the turn ends
  /// if nothing's left to do
  /// (`endIfDone`).
  func use() {
    carryOut()
    if !hasSkillLeft {
      showsSkills = false
    }
    endIfDone()
  }

  /// Whether the unit on turn can still
  /// use a skill (`Battle.canUse`).
  private var hasSkillLeft: Bool {
    actor.map {
      $0.unit.abilities.indices
        .contains(where: battle.canUse)
    } == true
  }

  /// Walks the planned move, then uses the
  /// planned skill. Nothing happens if it
  /// can't reach.
  private func carryOut() {
    guard let aimed, canUse else {
      return
    }
    walk()
    take(.use(aimed))
    lastTarget = aimed.target
    self.aimed = nil
    aimMoved = false
    chosen = nil
  }

  /// Carries out the plan (the planned
  /// skill too, if it reaches) and ends
  /// the turn; then the foes act.
  func endTurn() {
    carryOut()
    let before = battle
    try? battle.act(Turn(before: ghost))
    motion.walk(from: before, to: battle)
    motion.focus(centre)
    ghost = nil
    aimed = nil
    aimMoved = false
    lastTarget = nil
    chosen = nil
    moving = false
    showsSkills = false
    note = nil
    shown = []
    foesGo()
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
    note = nil
    steps = []
    shown = []
    foesGo()
  }

  /// The party's commander gives `order`,
  /// what it did shown under the arena;
  /// then, if a foe is up, its turn
  /// begins.
  func command(_ order: Order) {
    ordered = nil
    orderTarget = nil
    let mark = battle.log.count
    try? battle.command(order)
    motion.focus(centre)
    // What it did, without its turn's
    // start.
    shown = battle.log[mark...]
      .dropFirst()
      .map(says)
    foesGo()
  }

  /// Takes `step` in the battle. A step
  /// that can't be taken (the end, once
  /// someone has won) does nothing.
  func take(
    _ step: Step,
    reacting: Bool = true
  ) {
    switch step {
    case .begin:
      try? battle.beginTurn()
    case let .move(spot):
      let before = battle
      try? battle.move(to: spot)
      motion.walk(from: before, to: battle)
    case let .use(action):
      let before = battle
      try? battle.use(
        action.ability,
        on: action.target,
        reacting: reacting
      )
      motion.perform(
        action, from: before, to: battle
      )
    case .end:
      try? battle.endTurn()
      motion.focus(centre)
    }
  }
}

extension Fight {
  /// Resolve skipped steps immediately.
  /// Preserve the party’s queued action.
  func fastForward() {
    var saved = motion
    saved.skipFocus()
    while isFoesTurn, question == nil {
      advance()
    }
    saved.focus(centre)
    motion = saved
  }
}
