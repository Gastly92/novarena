import RuleSteward

/// What the commander can order on its
/// turn, picked before the ally it goes
/// to, as a skill is before its target.
enum OrderKind: CaseIterable {
  case restore, ward

  /// The order for unit `id`.
  func on(_ id: Int) -> Order {
    self == .restore
      ? .restore(id) : .ward(id)
  }
}

/// The commander's turn: an order picked,
/// then aimed at an ally by a tap on it
/// in the arena or on its portrait
/// (`select`), or by the picker, then
/// given.
extension Fight {
  /// Picks `kind`, aimed at the ally
  /// picked, if any; or unpicks it if
  /// it's picked.
  func pick(_ kind: OrderKind) {
    ordered = ordered == kind ? nil : kind
    orderTarget = nil
    if let inspected {
      aimOrder(at: inspected)
    }
  }

  /// Whether the order picked can go to
  /// unit `id`: an ally up, with something
  /// to restore, or not yet warded.
  func canOrder(_ id: Int) -> Bool {
    guard let ordered else {
      return false
    }
    return battle.canCommand(ordered.on(id))
  }

  /// Aims the order picked at unit `id`,
  /// an ally up, even one it can't go to
  /// (from 0.0.43: picking one changed
  /// nothing, so the preview looked
  /// stuck); `orderSays` says why not.
  /// Any other unit drops the aim, so the
  /// order follows what's picked.
  func aimOrder(at id: Int) {
    let unit = battle.units[id]
    let ally = unit.isUp
      && unit.side == .party
    orderTarget = ordered != nil && ally
      ? id : nil
  }

  /// The order picked, on the ally picked,
  /// if it can go there; none until both
  /// are.
  var plannedOrder: Order? {
    guard let ordered, let orderTarget,
      canOrder(orderTarget)
    else { return nil }
    return ordered.on(orderTarget)
  }

  /// What the order aimed would do: what
  /// a restore would mend, or whose hits a
  /// ward soaks; or why it can't go there.
  var orderSays: String? {
    guard let ordered, let orderTarget
    else { return nil }
    let name = battle.units[orderTarget]
      .unit.name
    guard ordered == .restore else {
      guard canOrder(orderTarget) else {
        return String(localized: """
          \(name) was warded already \
          this battle
          """)
      }
      let hits = Battle.wardHits
      return String(localized: """
        Soaks \(name)'s next \(hits) hits
        """)
    }
    return restoreSays(orderTarget)
      ?? String(localized: """
        \(name) has nothing to restore
        """)
  }

  /// The planned order's button: "Restore
  /// Oswin", "Ward Gerald"; none until an
  /// order is aimed.
  var orderTitle: String? {
    guard let ordered, let orderTarget
    else { return nil }
    let name = battle.units[orderTarget]
      .unit.name
    guard ordered == .ward else {
      return String(
        localized: "Restore \(name)"
      )
    }
    return String(localized: "Ward \(name)")
  }

  /// Gives the planned order, if there is
  /// one.
  func giveOrder() {
    if let plannedOrder {
      command(plannedOrder)
    }
  }
}
