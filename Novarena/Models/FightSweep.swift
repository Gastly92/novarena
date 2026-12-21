import RuleSteward

/// Skills with no target (0.0.72): what
/// one would do, and its plan.
extension Fight {
  /// What `skill` would do used on unit
  /// `id` from the planned spot, or,
  /// with no target, used; none if it
  /// can't be.
  func outlook(
    on id: Int,
    with skill: Int?
  ) -> Forecast? {
    let aim = sweeps(skill) ? actor?.id : id
    return aim
      .flatMap { plan(on: $0, with: skill) }
      .flatMap { try? battle.forecast($0) }
  }

  /// Whether `skill` has no target
  /// (0.0.72): it lands on every foe in
  /// its reach, and is planned on the
  /// unit on turn itself.
  func sweeps(_ skill: Int?) -> Bool {
    let all = actor?.unit.abilities ?? []
    return skill.map {
      all.indices.contains($0)
        && all[$0].aim == .around
    } ?? false
  }

  /// Drops the plan as another unit is
  /// picked (`cancel`), unless the
  /// picked skill has no target: its
  /// plan is on no one.
  func unplan() {
    if !sweeps(chosen) {
      cancel()
    }
  }
}

extension Forecast {
  /// Everyone it lands on: the strike's
  /// unit, then each its area catches.
  var hits: [Strike] {
    [strike].compactMap(\.self) + splashes
  }
}

/// Skills that give a status (0.0.73).
extension Fight {
  /// Why `skill`, a heal or one that
  /// gives a status, can't be used on
  /// ally `id`: nothing to mend, it has
  /// the status already, or it's a
  /// stance, for the unit itself.
  func whyNot(
    _ id: Int,
    by skill: Int?
  ) -> String {
    let status = skill.flatMap {
      actor?.unit.abilities[$0].grants
    }
    guard let status else {
      return String(
        localized: "Nothing to mend"
      )
    }
    let name = status.name
    let has = battle.units[id].statuses
      .contains { $0.status == status }
    return has
      ? String(localized: "Already \(name)")
      : String(localized: "Only for itself")
  }
}
