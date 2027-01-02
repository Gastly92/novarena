import RuleSteward

/// The skills on the turn card (0.0.54):
/// one height, a list that scrolls, a
/// skill's Info in its place, and Back
/// and Use at the foot.
extension Fight {
  /// Whether the turn card keeps one
  /// height: while the skills are open,
  /// so it holds still as Info opens or
  /// a plan comes and goes (0.0.53's
  /// feedback: Info grew the list, and
  /// Use changed its height); and on the
  /// commander's turn, whichever ally is
  /// picked (0.0.54's: it grew with the
  /// ally's layers).
  var holdsCard: Bool {
    guard outcome == nil, !isPlayed
    else { return false }
    return isCommanding
      || actor != nil && level == .skills
  }

  /// What skill `index`'s row says it
  /// would do: with a plan, the planned
  /// skill's what the plan does, when
  /// it reaches or nothing says why not
  /// (others' say nothing); else what
  /// it would do to its target
  /// (`skillPreview`).
  func rowPreview(_ index: Int) -> [String] {
    guard let aimed else {
      return skillPreview(index)
    }
    guard aimed.ability == index,
      canUse || reachSays == nil
    else { return [] }
    return preview(of: aimed.target)
  }

  /// What to do before Use goes on, when
  /// nothing's planned: pick a skill, or
  /// then a target. None with a plan:
  /// `reachSays` says why it's off.
  var useHint: String? {
    guard aimed == nil else {
      return nil
    }
    guard chosen != nil else {
      return String(localized: """
        Pick a skill, then a target
        """)
    }
    guard blast(chosen) == nil else {
      return String(localized: """
        Pick a spot: tap the ground, or \
        a unit
        """)
    }
    return String(localized: """
      Pick a target: tap it, or step \
      with the arrows
      """)
  }

  /// Opens skill `index`'s Info in place
  /// of the list. Nothing else changes:
  /// reading never picks, plans or uses.
  func readInfo(_ index: Int) {
    skillInfo = index
  }

  /// The skill list's line naming its
  /// focus, and why it's that one; none
  /// without one.
  var focusSays: String? {
    guard let focus else {
      return nil
    }
    let name = battle.name(of: focus)
    guard focus == lastTarget else {
      return String(localized: """
        Previews against \(name), the \
        unit picked
        """)
    }
    return String(localized: """
      Previews against \(name), your \
      last target
      """)
  }
}
