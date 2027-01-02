import RuleSteward

/// The price list (from 0.0.62): what an
/// ability's power is, by what it gives
/// up or gets, so powers sit round 1000
/// and a new skill has a number to start
/// from. A plain skill (free, the usual
/// wait, up close, the turn's main
/// action) is 1000. A unit's own skill
/// can sit off the list, on purpose (an
/// archer's weak knife): `PriceTests`
/// names each that does. With the tests
/// until the app shows or uses a price.
extension Ability {
  /// What a plain skill's power is.
  static let plain = 1000

  /// Its power by the list: 1000, less
  /// for a light wait (80%) and more for
  /// a heavy one (140%), 90% from afar,
  /// half as a bonus action, 90% if it
  /// leaves a status, 90% if it takes
  /// statuses off, 95% if it does more
  /// against a status (it needs one
  /// there), 60% aimed around or as a
  /// cone (it lands on everyone caught;
  /// a blast or a line, narrower, is at
  /// full); then 5 more
  /// a point of stamina or charge it
  /// costs, 10 a point of mana (which
  /// comes back half as fast). A skill
  /// that only gives a status has none.
  var listPower: Int {
    guard grants == nil else {
      return 0
    }
    var power = Self.plain
    switch weight {
    case .light:
      power = power * 80 / 100
    case .normal:
      break
    case .heavy:
      power = power * 140 / 100
    }
    if case .ranged = reach {
      power = power * 90 / 100
    }
    if bonus != nil {
      power /= 2
    }
    if inflicts != nil {
      power = power * 90 / 100
    }
    if strips != nil {
      power = power * 90 / 100
    }
    if preys != nil {
      power = power * 95 / 100
    }
    if case .cone = aim {
      power = power * 60 / 100
    }
    if aim == .around {
      power = power * 60 / 100
    }
    let paid = costs.map { kind, cost in
      cost * (kind == .mana ? 10 : 5)
    }
    return power + paid.reduce(0, +)
  }
}
