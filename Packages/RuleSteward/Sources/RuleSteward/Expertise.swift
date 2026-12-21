/// A field of skill an ability belongs to:
/// blades, shields, fire magic… An open
/// list, like `Kind`. A unit's expertise
/// in it is in each ability's power
/// (from 0.0.61: levels 1 to 5 scaled it
/// 60% to 140%, which only a skill's one
/// unit ever used); it comes back, a
/// percent a discipline, once skills
/// move between units.
public struct Discipline: Hashable,
  Sendable {
  /// Its name, for display.
  public let name: String

  /// A discipline.
  public init(_ name: String) {
    self.name = name
  }

  /// Swords and knives.
  public static let blades = Self("blades")
  /// Fighting with a shield.
  public static let shields = Self("shields")
  /// Fists, claws and bodies.
  public static let unarmed = Self("unarmed")
  /// Fire magic.
  public static let fire = Self("fire")
  /// Maces, hammers and clubs.
  public static let maces = Self("maces")
  /// Bows and crossbows.
  public static let bows = Self("bows")
  /// Ice and cold magic.
  public static let frost = Self("frost")
  /// Holy magic: blessings and healing.
  public static let faith = Self("faith")
  /// Guns, blasters and lasers.
  public static let guns = Self("guns")
  /// Swarms, fields and repairs.
  public static let machines = Self(
    "machines"
  )
  /// Lightning, magic or machine.
  public static let lightning = Self(
    "lightning"
  )
}
