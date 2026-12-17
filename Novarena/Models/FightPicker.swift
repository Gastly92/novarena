import RuleSteward

/// The target picker (D1d): arrows on a
/// party unit's turn step through every
/// other unit, nearest first, the one
/// picked ringed in the arena and the
/// camera moved to it; on the
/// commander's, through the allies up.
extension Fight {
  /// Whether the picker shows: on a party
  /// unit's or the commander's turn, the
  /// battle not over.
  var picks: Bool {
    outcome == nil && !isFoesTurn
      && actor != nil
  }

  /// Whether the turn card shows the
  /// picker: with the skills or the move
  /// open (from 0.0.41: picking a target
  /// is part of those, so it belongs on
  /// the card, not the top bar), and on
  /// the commander's turn (from 0.0.43).
  var picksInCard: Bool {
    picks
      && (isCommanding || level != .commands)
  }

  /// Every unit but the one on turn (foes,
  /// allies and the knocked out), nearest
  /// first from where it stood as its
  /// turn began (`turnFrom`), so the order
  /// holds still while it moves; list
  /// order on a tie. On the commander's
  /// turn, the allies up, in turn order.
  /// None off the party's turn.
  var targets: [Int] {
    guard picks, let actor else {
      return []
    }
    guard !isCommanding else {
      return battle.queue.filter {
        battle.units[$0].side == .party
      }
    }
    let from = turnFrom ?? actor.place
    let others = battle.units
      .filter { $0.id != actor.id }
      .map {
        ($0.place.squared(to: from), $0.id)
      }
      .sorted { $0 < $1 }
      .map(\.1)
    return others + [actor.id]
  }

  /// Picks the next target (`offset` 1)
  /// or the one before (-1), round from the
  /// last to the first; with none picked,
  /// the nearest or the furthest.
  func step(_ offset: Int) {
    let all = targets
    guard !all.isEmpty else {
      return
    }
    let count = all.count
    let index = picked
      .flatMap {
        all.firstIndex(of: $0.id)
      }
      .map {
        ($0 + offset + count) % count
      }
      ?? (offset > 0 ? 0 : count - 1)
    pick(all[index])
  }

  /// Unit `id` picked by the picker: the
  /// camera eases from where it is, a pan
  /// by hand forgotten, only as far as
  /// keeps it in view (`BattleMotion
  /// .glide`; from 0.0.53, it jumped to
  /// centre it); on the
  /// commander's turn, the order picked
  /// aims at it, an ally centred
  /// (`pickAlly`); a skill picked that can
  /// be used on it aims at it (as a tap
  /// does), else its plan goes. The move
  /// then offers to walk toward it;
  /// nothing is walked until asked.
  func pick(_ id: Int) {
    note = nil
    inspected = id
    forgetPan()
    motion.glide(to: battle.units[id].place)
    if isCommanding {
      pickAlly(id)
    } else if canAim(at: id) {
      aim(at: id)
    } else {
      cancel()
    }
  }
}
