import RuleSteward
import SwiftUI

/// The arena from above, to scale, the
/// shape of a running track: each
/// unit a circle its size, the unit on
/// turn ringed with what's left of its
/// Move shaded, the planned move as a
/// dashed ghost, and foes the picked skill
/// reaches ringed, and the zones of units
/// watched. Dragging moves the ghost; a
/// tap places it, turns a unit's zone on
/// or off, or with a skill picked, picks
/// a foe.
/// Initials come from the rules, so they
/// carry a `data-` identifier.
struct ArenaView: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    let arena = fight.battle.arena
    GeometryReader { space in
      let map = ArenaMap(
        arena, width: space.size.width
      )
      drawing(on: map)
      .contentShape(Rectangle())
      .accessibilityElement()
      .accessibilityLabel("Arena")
      .accessibilityAddTraits(.isButton)
      .testID("arena")
      .gesture(touch(on: map))
    }
    .aspectRatio(
      ArenaMap.ratio(arena),
      contentMode: .fit
    )
    .clipShape(Capsule())
  }

  /// Everything in the arena, back to
  /// front: the floor, its ground, the
  /// zones, the walls, the unit on turn's
  /// range (with the move open), the
  /// units, the planned move
  /// and the skill's reach.
  private func drawing(
    on map: ArenaMap
  ) -> some View {
    ZStack(alignment: .topLeading) {
      Capsule()
        .fill(Color(
          .secondarySystemGroupedBackground
        ))
      GroundView(
        grounds: fight.battle.arena.grounds,
        map: map
      )
      zones(on: map)
      walls(on: map)
      if fight.showsRange {
        range(on: map)
      }
      ForEach(fight.battle.units) {
        token($0, on: map)
      }
      if let actor = fight.actor,
        let spot = fight.ghost {
        ghost(of: actor, at: spot, on: map)
      }
      if let reach = fight.reach {
        ring(reach, on: map)
      }
    }
  }

  /// The zones of units watched.
  private func zones(
    on map: ArenaMap
  ) -> some View {
    ForEach(
      Array(fight.zones.enumerated()),
      id: \.offset
    ) {
      zone($0.element, on: map)
    }
  }

  /// The walls still standing in the
  /// arena.
  private func walls(
    on map: ArenaMap
  ) -> some View {
    let all = fight.battle.arena.standing
    return ForEach(
      Array(all.enumerated()),
      id: \.offset
    ) {
      wall($0.element, on: map)
    }
  }

  /// A drag moves the ghost; a tap, once
  /// let go, places it or picks a foe.
  private func touch(
    on map: ArenaMap
  ) -> some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged {
        touched($0, on: map)
      }
      .onEnded {
        touched($0, on: map, lifted: true)
      }
  }

  /// Passes a touch on to the fight.
  private func touched(
    _ touch: DragGesture.Value,
    on map: ArenaMap,
    lifted: Bool = false
  ) {
    let moved = !ArenaMap.isTap(
      touch.translation
    )
    fight.touch(
      map.spot(at: touch.location),
      moved: moved,
      lifted: lifted
    )
  }

  /// Where the unit on turn can still walk
  /// to and stop (`Battle.moveArea`),
  /// shaded spot by spot: round what's in
  /// the way, not past it.
  private func range(
    on map: ArenaMap
  ) -> some View {
    let side = map.points(Battle.areaCell)
    return Path { path in
      for spot in fight.battle.moveArea {
        let middle = map.location(of: spot)
        path.addRect(CGRect(
          x: middle.x - side / 2,
          y: middle.y - side / 2,
          width: side,
          height: side
        ))
      }
    }
    .fill(.tint.opacity(0.12))
  }

  /// Where a unit could act next turn, a
  /// shaded circle: red for harm, green
  /// for heals; outlined solid for a foe,
  /// dashed for the party.
  private func zone(
    _ zone: Zone,
    on map: ArenaMap
  ) -> some View {
    let across = map.points(
      2 * zone.radius
    )
    let ours = zone.side == .party
    let line = StrokeStyle(
      lineWidth: 1, dash: ours ? [4, 3] : []
    )
    let color: Color = zone.heals
      ? .green : .red
    return Circle()
      .fill(color.opacity(0.12))
      .overlay {
        Circle().stroke(
          color.opacity(0.5), style: line
        )
      }
      .frame(width: across, height: across)
      .position(
        map.location(of: zone.center)
      )
  }

  /// A wall, filled, fainter as it wears
  /// down.
  private func wall(
    _ wall: Wall,
    on map: ArenaMap
  ) -> some View {
    let whole = Double(wall.left)
      / Double(wall.points)
    return Rectangle()
      .fill(Color(.systemGray3))
      .opacity(0.4 + 0.6 * whole)
      .frame(
        width: map.points(wall.width),
        height: map.points(wall.height)
      )
      .position(
        map.location(of: Point(
          x: wall.x + wall.width / 2,
          y: wall.y + wall.height / 2
        ))
      )
  }

  /// How far the picked skill reaches, a
  /// dashed ring.
  private func ring(
    _ reach: (center: Point, radius: Int),
    on map: ArenaMap
  ) -> some View {
    let across = map.points(
      2 * reach.radius
    )
    return Circle()
      .stroke(
        .orange,
        style: StrokeStyle(
          lineWidth: 1.5, dash: [6, 4]
        )
      )
      .frame(width: across, height: across)
      .position(
        map.location(of: reach.center)
      )
  }

  /// A unit's circle, with its initial.
  private func token(
    _ unit: BattleUnit,
    on map: ArenaMap
  ) -> some View {
    let across = map.points(
      2 * unit.unit.size.radius
    )
    return Circle()
      .fill(
        unit.isUp ? unit.side.color : .gray
      )
      .opacity(unit.isUp ? 1 : 0.4)
      .overlay { ring(unit) }
      .frame(width: across, height: across)
      .overlay {
        Text(verbatim: unit.initial)
          .font(.caption2.bold())
          .foregroundStyle(.white)
          .fixedSize()
          .testID("data-token-\(unit.id)")
      }
      .position(map.location(of: unit.place))
  }

  /// A ring on units the picked ability
  /// reaches (the unit on turn too, healing
  /// itself) or the commander's picked
  /// order can go to; a dashed red one on
  /// the planned skill's target out of
  /// reach; else on the unit on turn (none
  /// on the commander's).
  @ViewBuilder
  private func ring(
    _ unit: BattleUnit
  ) -> some View {
    if fight.inReach(unit.id)
      || fight.canOrder(unit.id) {
      Circle().stroke(.orange, lineWidth: 3)
    } else if unit.id
      == fight.aimed?.target {
      Circle().stroke(
        .red,
        style: StrokeStyle(
          lineWidth: 3, dash: [4, 3]
        )
      )
    } else if unit.id == fight.ringed {
      Circle().stroke(.primary, lineWidth: 2)
    }
  }

  /// Where `actor` would move: a dashed
  /// line along its walk there (round
  /// what's in the way), and a dashed
  /// circle its size.
  private func ghost(
    of actor: BattleUnit,
    at spot: Point,
    on map: ArenaMap
  ) -> some View {
    let dash = StrokeStyle(
      lineWidth: 2, dash: [4, 3]
    )
    let across = map.points(
      2 * actor.unit.size.radius
    )
    return ZStack(alignment: .topLeading) {
      Path {
        $0.addLines(fight.route.map {
          map.location(of: $0)
        })
      }
      .stroke(.secondary, style: dash)
      Circle()
        .stroke(
          actor.side.color, style: dash
        )
        .frame(width: across, height: across)
        .position(map.location(of: spot))
    }
  }
}
