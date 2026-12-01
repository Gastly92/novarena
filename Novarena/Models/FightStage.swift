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
    /// The same, skills open, Sword Cut
    /// picked: no foe in reach.
    case aiming
    /// Gerald's second turn, with a move
    /// planned that puts Ashka in Sword
    /// Cut's reach, but not Kestrel-9 (no
    /// walk round Ashka gets there this
    /// turn).
    case planned
    /// The same, after Sword Cut and
    /// Pommel Strike on Ashka: the turn
    /// still to end.
    case acted
    /// Six turns in.
    case middle
    /// The same, with every zone on.
    case zones
    /// Eleven turns in: Oswin exposed (by
    /// Ashka's claw), his turn, the
    /// actions open (short, so his row
    /// shows).
    case exposed
    /// Played to the end.
    case end
    /// Gerald's first turn ended without
    /// moving: Ashka's turn begun, then her
    /// move shown, a step at a time.
    case foes
    /// The same, played to the last step
    /// of the foes' turns (Kestrel-9's
    /// ending): Next, no Skip.
    case lastStep
    /// Gerald's first turn, the move open,
    /// Ashka tapped: walk up close (into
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
    /// Ashka's turn begun.
    case warded
    /// Gerald's first turn in the fen, a
    /// move planned toward the bog: its
    /// mud cuts his range short.
    case fen
    /// The approaching stage with the
    /// skills open: each previewed against
    /// Ashka, the foe walked toward.
    case focused
    /// Gerald's first turn on the ramparts,
    /// a move planned up onto the upper
    /// one: the climb cuts his range short.
    case ramparts
    /// Gerald's first turn, Oswin tapped
    /// with the move open: a walk planned
    /// to touch him, arrows circling round
    /// him.
    case circling
    /// Gerald and Maren against the same
    /// foes, six turns in: Maren's turn,
    /// Mend Wounds picked, Gerald's plate
    /// worn and in her reach, every zone
    /// on.
    case healing
    /// Gerald and Isolde against Ashka and
    /// Wren, Isolde near the foes: her
    /// first turn, Chill Touch picked and a
    /// move planned beside Wren, who would
    /// dodge it.
    case dodging
    /// The same lineup: Ashka's first turn,
    /// her Fireball about to be cast near
    /// Isolde, who can counter it.
    case countering
    /// Gerald's first turn among the
    /// pillars, a move planned past one:
    /// the walk goes round it.
    case walled
    /// The same, a move planned beside the
    /// top left pillar and Sword Cut aimed
    /// at it.
    case breaking
  }
}

/// How each stage of the sample battle is
/// set up for its screen.
extension Fight.Stage {
  /// The stage battle screen `screen`
  /// shows; none for other screens.
  init?(screen: ScreenID) {
    let stages: [ScreenID: Self] = [
      .battle: .start,
      .battleMoving: .moving,
      .battleAiming: .aiming,
      .battlePlanned: .planned,
      .battleActed: .acted,
      .battleMiddle: .middle,
      .battleZones: .zones,
      .battleEnd: .end,
      .battleHealing: .healing,
      .battleExposed: .exposed,
      .battleFoes: .foes,
      .battleLastStep: .lastStep,
      .battleApproaching: .approaching,
      .battleEdge: .edge,
      .battleCircling: .circling,
      .battleCommanding: .commanding,
      .battleWarded: .warded,
      .battleDodging: .dodging,
      .battleCountering: .countering,
      .battleWalls: .walled,
      .battleBreaking: .breaking,
      .battleFen: .fen,
      .battleFocus: .focused,
      .battleRamparts: .ramparts,
    ]
    guard let stage = stages[screen] else {
      return nil
    }
    self = stage
  }

  /// Where the ground stages plan a move
  /// to: the fen's bog, or up on the
  /// upper rampart.
  private var groundSpot: Point {
    self == .fen
      ? Point(x: 750, y: 400)
      : Point(x: 750, y: 135)
  }

  /// Where it's fought: among the
  /// pillars, in the fen, or in the open.
  private var arena: Arena {
    switch self {
    case .walled, .breaking:
      .pillars
    case .fen:
      .fen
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
    self == .commanding || self == .warded
  }

  /// The battle it starts from: who
  /// fights, where, and whether the party
  /// has a commander.
  var battle: Battle {
    Battle(
      party: party,
      foes: reacts ? [.ashka, .wren]
        : [.ashka, .kestrel],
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

  /// Who fights for the party.
  private var party: [Unit] {
    switch self {
    case .healing:
      [.gerald, .maren]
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
      .lastStep, .approaching,
      .edge, .circling, .commanding, .warded,
      .dodging, .countering, .walled,
      .breaking, .fen, .focused, .ramparts:
      0
    case .planned, .acted:
      4
    case .middle, .zones, .healing:
      6
    case .exposed:
      11
    case .end:
      200
    }
  }

  /// The plans and picks this stage starts
  /// with, once the foes have acted.
  @MainActor
  func setUp(_ fight: Fight) {
    switch self {
    case .start, .middle, .end:
      break
    case .exposed:
      fight.panel = .actions
    case .foes, .lastStep:
      foes(fight)
    case .edge, .walled:
      fight.place(Point(x: 750, y: 200))
    case .fen, .ramparts:
      fight.place(groundSpot)
    case .breaking:
      breaking(fight)
    case .approaching:
      fight.tap(fight.battle.units[2].place)
    case .focused:
      fight.tap(fight.battle.units[2].place)
      fight.panel = .skills
    case .circling:
      fight.tap(fight.battle.units[1].place)
    case .dodging, .countering:
      reactions(fight)
    case .commanding, .warded:
      commander(fight)
    case .zones:
      fight.showsZones = true
    case .moving:
      fight.place(Point(x: 450, y: 200))
    case .aiming:
      fight.panel = .skills
      fight.choose(0)
    case .planned:
      fight.panel = .skills
      fight.place(Point(x: 820, y: 250))
      fight.choose(0)
      fight.target(2)
    case .acted:
      fight.place(Point(x: 820, y: 250))
      fight.choose(0)
      fight.target(2)
      fight.use()
      fight.choose(2)
      fight.target(2)
      fight.use()
    case .healing:
      fight.panel = .skills
      fight.choose(2)
      fight.showsZones = true
    }
  }

  /// The commander's stages: its second
  /// turn, two rounds on (Oswin worn), or
  /// Gerald warded on its first.
  @MainActor
  private func commander(_ fight: Fight) {
    fight.endTurn()
    guard self == .commanding else {
      fight.command(.ward(0))
      return
    }
    fight.command(.pass)
    for _ in 0..<2 {
      fight.skip()
      fight.endTurn()
    }
  }

  /// The breaking stage: beside the top
  /// left pillar, Sword Cut aimed at it.
  @MainActor
  private func breaking(_ fight: Fight) {
    fight.panel = .skills
    fight.place(Point(x: 505, y: 200))
    fight.choose(0)
    let pillar = fight.battle.target(wall: 0)
    fight.target(pillar)
  }

  /// The reactions' stages: after
  /// Gerald's turn, Isolde's.
  @MainActor
  private func reactions(_ fight: Fight) {
    fight.endTurn()
    guard self == .dodging else {
      fight.endTurn()
      fight.advance()
      return
    }
    fight.panel = .skills
    fight.place(Point(x: 840, y: 340))
    fight.choose(3)
  }

  /// The foes' stages: Gerald's turn ended,
  /// Ashka's move shown, or played to the
  /// last step.
  @MainActor
  private func foes(_ fight: Fight) {
    fight.endTurn()
    fight.advance()
    while self == .lastStep,
      fight.isFoesTurn,
      !fight.isLastStep {
      fight.advance()
    }
  }
}
