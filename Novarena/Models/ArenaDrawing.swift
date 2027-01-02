import ArenaArt
import CoreGraphics
import RuleSteward

/// Everything the arena shows, as plain
/// values: what `ArenaPaint` draws, back
/// to front. Built from a fight
/// (`Fight.drawing`), so the scene decides
/// nothing.
struct ArenaDrawing: Equatable {
  /// A unit's circle.
  struct Token: Equatable {
    /// The unit's id.
    let id: Int
    var place: Point
    let radius: Int
    /// Its initial (from the rules).
    let initial: String
    let side: Side
    let isUp: Bool
    let mark: Mark?
    /// Which way it faces (D4), in the
    /// arena's terms: its arrow.
    let facing: Point
    /// Whether it's the target: of the
    /// skill or order planned, else the
    /// unit picked. A diamond floats over
    /// it (0.0.54's notes).
    var targeted = false
    /// Whether it's exposed: up on its
    /// last stand, every layer gone. A
    /// red ring rims its circle (0.0.58's
    /// notes: a foe looked beaten, but
    /// fought on).
    var exposed = false
  }

  /// The ring round a token.
  enum Mark: Equatable {
    /// The picked skill reaches it, or
    /// the commander's order can go to it.
    case reach
    /// The planned skill's target, out of
    /// reach: dashed red.
    case missed
    /// The unit picked (the picker's
    /// target): gold.
    case picked
    /// The unit on turn.
    case turn
  }

  /// A rectangle in the arena: a patch of
  /// ground, or a wall.
  struct Box: Equatable {
    let x: Int
    let y: Int
    let width: Int
    let height: Int
  }

  /// A patch of ground and its footing.
  struct Patch: Equatable {
    let box: Box
    let footing: Footing
  }

  /// A wall, and how much of it is left,
  /// in percent.
  struct Block: Equatable {
    let box: Box
    let left: Int
  }

  /// A circle: a skill's reach.
  struct Ring: Equatable {
    let center: Point
    let radius: Int
  }

  /// The planned move: the walk there
  /// and a circle the unit's size.
  struct Ghost: Equatable {
    let spot: Point
    let radius: Int
    let side: Side
    let route: [Point]
    /// The way the unit would end its
    /// turn facing, there.
    let facing: Point
  }

  let width: Int
  let height: Int
  let patches: [Patch]
  let zones: [Zone]
  let walls: [Block]
  /// Where the unit on turn can walk to
  /// and stop, a spot a cell (`cell` cm
  /// square); empty unless it can plan a
  /// move.
  let range: [Point]
  let cell: Int
  let tokens: [Token]
  let ghost: Ghost?
  let reach: Ring?
  /// Where the planned skill lands, if
  /// it's aimed at a spot (0.0.95).
  var blast: Ring?
  /// The planned skill's outline, if
  /// it's a cone or a line (0.0.96),
  /// corner by corner; else empty.
  var shape = [Point]()
  var motion = BattleMotion()
  var models = [Int: String]()

  /// `range` as the scene draws it: one
  /// smooth outline round it, and one
  /// round each hole (D2), in centimetres.
  var outline: [[CGPoint]] {
    ArenaOutline.loops(range, cell: cell)
  }

  /// Whether `token`, up, stands in front
  /// of another unit up and hides part of
  /// it: drawn see-through then, so the
  /// one behind shows (0.0.47).
  func covers(_ token: Token) -> Bool {
    let front = Self.figure(token)
    return token.isUp && tokens.contains {
      let back = Self.figure($0)
      return $0.isUp
        && back.maxY < front.maxY
        && back.intersects(front)
    }
  }

  /// Where `token`'s body stands, in
  /// points from the arena's corner at
  /// no zoom, y down.
  private static func figure(
    _ token: Token
  ) -> CGRect {
    let foot = ArenaScale.offset(
      x: Double(token.place.x),
      y: Double(token.place.y),
      zoom: 1
    )
    let size = ArenaCamera.body(
      radius: token.radius
    )
    return CGRect(
      x: foot.dx - size.width / 2,
      y: foot.dy - size.height,
      width: size.width,
      height: size.height
    )
  }
}

extension Fight {
  /// What the arena shows now.
  var drawing: ArenaDrawing {
    let arena = battle.arena
    return ArenaDrawing(
      width: arena.width,
      height: arena.height,
      patches: arena.grounds.map {
        ArenaDrawing.Patch(
          box: ArenaDrawing.Box(
            x: $0.x,
            y: $0.y,
            width: $0.width,
            height: $0.height
          ),
          footing: $0.footing
        )
      },
      zones: zones,
      walls: arena.standing.map {
        ArenaDrawing.Block(
          box: ArenaDrawing.Box(
            x: $0.x,
            y: $0.y,
            width: $0.width,
            height: $0.height
          ),
          left: 100 * $0.left / $0.points
        )
      },
      range: showsRange
        ? battle.moveArea : [],
      cell: Battle.areaCell,
      tokens: battle.units.map(token),
      ghost: plannedGhost,
      reach: reach.map {
        ArenaDrawing.Ring(
          center: $0.center,
          radius: $0.radius
        )
      },
      blast: blastRing,
      shape: shapeOutline,
      motion: motion,
      models: BattleMotion.models(battle)
    )
  }

  /// `unit`'s token.
  private func token(
    _ unit: BattleUnit
  ) -> ArenaDrawing.Token {
    ArenaDrawing.Token(
      id: unit.id,
      place: unit.place,
      radius: unit.unit.size.radius,
      initial: unit.initial,
      side: unit.side,
      isUp: unit.isUp,
      mark: mark(unit.id),
      facing: heading(of: unit),
      targeted: unit.id == marked,
      exposed: unit.isExposed
    )
  }

  /// The target the diamond marks: the
  /// planned skill's or order's, else
  /// the unit picked.
  private var marked: Int? {
    aimed?.target ?? orderTarget
      ?? picked?.id
  }

  /// The ring on unit `id`: the picked
  /// skill reaches it (the unit on turn
  /// too, healing itself) or the
  /// commander's order can go to it; it's
  /// the planned skill's target, out of
  /// reach; it's on turn (none on the
  /// commander's); or it's the unit
  /// picked.
  private func mark(
    _ id: Int
  ) -> ArenaDrawing.Mark? {
    if inReach(id) || canOrder(id) {
      .reach
    } else if id == aimed?.target {
      .missed
    } else if id == ringed {
      .turn
    } else if id == picked?.id {
      .picked
    } else {
      nil
    }
  }

  /// The planned move, if there's one.
  private var plannedGhost:
    ArenaDrawing.Ghost? {
    guard let actor, let ghost else {
      return nil
    }
    return ArenaDrawing.Ghost(
      spot: ghost,
      radius: actor.unit.size.radius,
      side: actor.side,
      route: route,
      facing: ending(of: actor)
    )
  }
}
