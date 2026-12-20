/// An area round a hit (0.0.67): the
/// skill's target takes it whole, and
/// every other unit of the target's side
/// standing near takes a share. So how
/// close a side stands matters, and big
/// units are caught more easily.
public struct Splash: Sendable, Hashable {
  /// How far from the unit hit it
  /// catches others, edge to edge, in
  /// centimetres.
  public let radius: Int
  /// The share of the hit's damage the
  /// others take, in percent.
  public let percent: Int

  public init(radius: Int, percent: Int) {
    self.radius = radius
    self.percent = percent
  }
}

extension Battle {
  /// The splash of `ability`, if it has
  /// one, round unit `struck`, which took
  /// the hit of `amount`: each other unit
  /// of its side still up and within the
  /// radius takes its share, in the
  /// battle's order, as a hit of its own
  /// (a ward soaks it, a layer can stop
  /// its status). None if the hit was
  /// dodged or countered; no one steps in
  /// for it, and it doesn't care which
  /// way they face. Never the actor's own
  /// side: units fight by themselves, and
  /// would burn their friends.
  mutating func splash(
    _ ability: Ability,
    round struck: Int,
    by amount: Int
  ) {
    guard let splash = ability.splash else {
      return
    }
    let centre = units[struck]
    for id in units.indices
    where id != struck && units[id].isUp
      && units[id].side == centre.side
      && near(
        units[id],
        centre,
        within: splash.radius
      ) {
      log.append(.splashes(Struck(
        name: units[id].unit.name, id: id
      )))
      strike(
        id,
        by: amount * splash.percent / 100,
        with: ability
      )
    }
  }
}
