import RuleSteward

extension Fight {
  /// How far into the sample battle a
  /// screen starts, for UI tests and
  /// snapshots.
  enum Stage {
    /// Gerald's first turn.
    case start
    /// The same, with a move planned to
    /// (450, 200).
    case moving
    /// The same, Holy Blade picked: no foe
    /// in reach.
    case aiming
    /// The same, Judgement Thrust picked and
    /// aimed at Kestrel-9, out of reach this
    /// turn.
    case short
    /// Gerald's second turn, with a move
    /// planned that puts Rosie in Sword
    /// Cut's reach, but not Kestrel-9 (no
    /// walk round Rosie gets there this
    /// turn).
    case planned
    /// The same, after Holy Blade and
    /// Hilt of Dawn on Rosie: the turn
    /// still to end.
    case acted
    /// Ten turns in, Gerald's turn: a walk
    /// up to Rosie (Oswin's rush pushed
    /// her off), Judgement Thrust used on
    /// her,
    /// then Hilt of Dawn aimed at her,
    /// which would knock her out (from
    /// 0.0.49: the strike blinks on her
    /// bars).
    case finishing
    /// Six turns in.
    case middle
    /// The same, with the foes' zones on,
    /// and Gerald's.
    case zones
    /// Seventeen turns in: Rosie knocked
    /// out, Oswin exposed (his last
    /// stand, guarding Gerald from
    /// Kestrel-9's lance), his turn.
    case exposed
    /// Played to the end.
    case end
    /// Gerald's first turn ended without
    /// moving: Rosie's turn begun, then her
    /// move shown, a step at a time.
    case foes
    /// The same, a step on: Rosie's
    /// Falling Star on Oswin, said
    /// over the arena (0.0.80).
    case striking
    /// Gerald's first turn, the move open,
    /// Rosie tapped: walk up close (into
    /// range greyed: no skill of his gets
    /// her in reach this turn).
    case approaching
    /// Gerald's first turn, a move planned
    /// to the east edge of his range: up
    /// and down slide along it.
    case edge
    /// With the party's commander: its
    /// second turn, Oswin worn.
    case commanding
    /// With the commander: Gerald's first
    /// turn ended, then Gerald warded, and
    /// Rosie's turn begun.
    case warded
    /// Gerald's first turn in the fen, a
    /// move planned toward the bog: its
    /// mud cuts his range short.
    case fen
    /// The approaching stage with Move off
    /// again and the skills open: each
    /// previewed against Rosie, the foe
    /// walked toward.
    case focused
    /// The focused stage with Holy Blade's
    /// Info open in place of the list
    /// (0.0.54).
    case reading
    /// Gerald's first turn on the ramparts:
    /// the upper one tapped with Move off
    /// (what it does shown), then a
    /// move planned up onto it: the climb
    /// cuts his range short.
    case ramparts
    /// Gerald inspecting the upper tower.
    case towers
    /// The commander's turn (as
    /// `commanding`), Restore picked and
    /// aimed at worn Oswin: what it would
    /// mend, and the button to give it.
    case ordering
    /// Gerald and Maren against Rosie and
    /// Gorrum (from 0.0.68: Oswin's rush
    /// pushed them apart), six turns in:
    /// Maren's turn,
    /// Grace picked, Gerald's plate
    /// worn and in her reach, every zone
    /// on.
    case healing
    /// Gerald and Isolde against Rosie and
    /// Wren, Isolde near the foes: her
    /// first turn, Chill Touch picked and a
    /// move planned beside Wren, who would
    /// dodge it.
    case dodging
    /// The same lineup: Rosie's first turn,
    /// her Falling Star about to be cast
    /// near Isolde, who can counter it.
    case countering
    /// Rosie and Kestrel-9 against Gerald
    /// and Oswin in the fen: Rosie's
    /// first turn, Falling Star aimed at
    /// the empty reeds near her (0.0.95).
    case blasting
    /// Gerald's first turn among the
    /// pillars, a move planned past one:
    /// the walk goes round it.
    case walled
    /// The same, a move planned beside the
    /// top left pillar and Hilt of Dawn
    /// (crush: a blade can't chip stone)
    /// aimed at it.
    case breaking
    /// Five a side, with the commander:
    /// more seats in the turn order than
    /// fit in a row.
    case crowded
    /// The same, the row moved along to
    /// its last seats.
    case order
    /// Gerald's first turn, the skills
    /// open and the picker stepped once:
    /// the nearest unit picked.
    case picking
    /// Gerald's second turn (as
    /// `planned`, nothing planned), Holy
    /// Blade planned on Rosie with the
    /// picker and the walk undone: Get in
    /// reach walks into reach.
    case reaching
    /// Gerald's first turn, on the
    /// commands, Rosie tapped: she's the
    /// unit picked, at the top.
    case tapped
    /// Gerald's first turn, Wait choosing
    /// which way to face, a spot to the
    /// south west tapped (D4).
    case facing
    /// Gerald's first turn with auto
    /// battle on: the party plays itself,
    /// before its first step.
    case watching
  }
}

/// How each stage of the sample battle is
/// set up for its screen.
extension Fight.Stage {
  /// How it plays: by hand (turns ended
  /// by hand too), so the screens don't
  /// move with the defaults; watching,
  /// auto battle on.
  var settings: Settings {
    var played = Settings.manual
    played.autoParty = self == .watching
    return played
  }

  /// Whether it starts with Move on.
  private var moves: Bool {
    [
      .moving, .edge, .walled, .fen,
      .ramparts, .approaching,
    ].contains(self)
  }

  /// Where the stages about moving plan a
  /// move to, before anything else: the
  /// east edge of Gerald's range, the
  /// fen's bog, up on the upper rampart,
  /// or just right of him; none for the
  /// others.
  private var planned: Point? {
    switch self {
    case .edge, .walled:
      Point(x: 750, y: 200)
    case .fen:
      Point(x: 750, y: 400)
    case .ramparts:
      Point(x: 750, y: 135)
    case .moving:
      Point(x: 450, y: 200)
    default:
      nil
    }
  }

  /// Inspects the terrain, then plans
  /// the walk for stages that show one.
  @MainActor
  private func prepare(_ fight: Fight) {
    if self == .ramparts || self == .towers {
      fight.tap(Point(x: 750, y: 135))
    }
    if moves {
      fight.moving = true
    }
    if let planned {
      fight.place(planned)
    }
    if self == .blasting {
      blasting(fight)
    }
  }

  /// The field for this stage.
  private var arena: Arena {
    switch self {
    case .walled, .breaking:
      .pillars
    case .fen, .blasting:
      .fen
    case .towers:
      .towers
    case .ramparts:
      .ramparts
    default:
      .open
    }
  }

  /// Whether the party has a commander:
  /// only on its own screens, so the
  /// others keep the sample's timeline.
  private var commands: Bool {
    [
      .commanding, .warded, .ordering,
      .crowded, .order,
    ].contains(self)
  }

  /// The battle it starts from: who
  /// fights, where, and whether the party
  /// has a commander.
  var battle: Battle {
    Battle(
      party: party,
      foes: foes,
      arena: arena,
      places: reacts ? Self.near : nil,
      commander: commands ? .party : nil
    )
  }

  /// Whether it shows reactions.
  private var reacts: Bool {
    self == .dodging || self == .countering
  }

  /// Where the reactions' stages deploy:
  /// Isolde near the foes.
  private static let near = [
    Point(x: 400, y: 200),
    Point(x: 800, y: 300),
    Point(x: 1100, y: 200),
    Point(x: 1100, y: 600),
  ]

  /// Who fights against the party.
  private var foes: [Unit] {
    switch self {
    case .dodging, .countering:
      [.rosie, .wren]
    case .blasting:
      [.gerald, .oswin]
    case .healing:
      [.rosie, .gorrum]
    case .crowded, .order:
      [
        .rosie, .kestrel, .wren, .gorrum,
        .axiom,
      ]
    default:
      [.rosie, .kestrel]
    }
  }

  /// Who fights for the party.
  private var party: [Unit] {
    switch self {
    case .crowded, .order:
      [
        .gerald, .oswin, .maren, .isolde,
        .tamsin,
      ]
    case .healing:
      [.gerald, .maren]
    case .blasting:
      [.rosie, .kestrel]
    case .dodging, .countering:
      [.gerald, .isolde]
    default:
      [.gerald, .oswin]
    }
  }

  /// How many turns are played plainly
  /// first.
  var turns: Int {
    switch self {
    case .start, .moving, .aiming, .foes,
      .striking, .approaching, .short,
      .edge, .commanding, .warded,
      .dodging, .countering, .walled,
      .breaking, .fen, .focused, .reading,
      .ramparts,
      .ordering, .towers, .crowded,
      .order, .picking, .tapped, .facing,
      .watching, .blasting:
      0
    case .planned, .acted, .reaching:
      4
    case .middle, .zones, .healing:
      6
    case .finishing:
      10
    case .exposed:
      17
    case .end:
      200
    }
  }

  /// The plans and picks this stage starts
  /// with, once the foes have acted.
  @MainActor
  func setUp(_ fight: Fight) {
    prepare(fight)
    switch self {
    case .start, .middle, .end, .edge,
      .walled, .fen, .ramparts, .moving,
      .towers, .exposed, .crowded,
      .watching, .blasting:
      break
    case .order:
      fight.orderFrom = 8
    case .picking, .reaching:
      picker(fight)
    case .foes, .striking:
      foes(fight)
    case .breaking:
      breaking(fight)
    case .approaching, .tapped:
      fight.tap(fight.battle.units[2].place)
    case .focused, .reading:
      fight.moving = true
      fight.tap(fight.battle.units[2].place)
      fight.moving = false
      fight.showsSkills = true
      if self == .reading {
        fight.skillInfo = 0
      }
    case .dodging, .countering:
      reactions(fight)
    case .commanding, .warded, .ordering:
      commander(fight)
    case .zones:
      fight.showsZones = true
      fight.watch(0)
    case .aiming:
      fight.choose(0)
    case .short:
      fight.choose(1)
      fight.select(3)
    case .planned:
      fight.place(Point(x: 820, y: 250))
      fight.choose(0)
      fight.target(2)
    case .acted, .finishing:
      blade(fight)
    case .healing:
      fight.choose(2)
      fight.showsZones = true
    case .facing:
      fight.facing = true
      fight.tap(Point(x: 200, y: 700))
    }
  }
}
