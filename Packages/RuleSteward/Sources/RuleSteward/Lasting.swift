/// Statuses of the effects opened up in
/// 0.0.93: a poison (damage over time
/// of a kind that isn't fire), a haste
/// (a tax under 100) and a mend over
/// time.
public extension Status {
  /// Venom in the blood: 100 poison as
  /// each turn ends, for three turns.
  /// Only what lives takes it: it lands
  /// through leather, cloth or flesh.
  static let poisoned = Self(
    "Poisoned",
    effect: .harm(100, .poison),
    turns: 3,
    stoppedBy: [
      .metal, .wood, .stone, .ember,
      .energy,
    ]
  )

  /// Lifted by a prayer: every wait a
  /// fifth shorter. An enchantment.
  static let fervent = Self(
    "Fervent",
    effect: .tax(80),
    turns: 2,
    kind: .enchantment
  )

  /// A dressed wound: mends 150 as each
  /// turn ends, for three turns. An
  /// enchantment (for an ally or
  /// itself).
  static let bandaged = Self(
    "Bandaged",
    effect: .mend(150),
    turns: 3,
    kind: .enchantment
  )
}
