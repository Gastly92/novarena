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
/// (`select`), then given.
extension Fight {
  /// Picks `kind`, or unpicks it if it's
  /// picked; either way, no ally yet.
  func pick(_ kind: OrderKind) {
    ordered = ordered == kind ? nil : kind
    orderTarget = nil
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
  /// if it can go there.
  func aimOrder(at id: Int) {
    if canOrder(id) {
      orderTarget = id
    }
  }

  /// The order picked, on the ally picked;
  /// none until both are.
  var plannedOrder: Order? {
    guard let ordered, let orderTarget
    else { return nil }
    return ordered.on(orderTarget)
  }

  /// What the planned order would do: what
  /// a restore would mend, or a ward's
  /// hits.
  var orderSays: String? {
    guard let ordered, let orderTarget
    else { return nil }
    guard ordered == .restore else {
      let hits = Battle.wardHits
      return String(localized: """
        Soaks its next \(hits) hits
        """)
    }
    return restoreSays(orderTarget)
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
