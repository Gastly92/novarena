import ArenaArt
import RuleSteward
import SpriteKit
import SwiftUI

/// The arena seen at a slant
/// (`ArenaScale`), filling its space: a
/// SpriteKit scene (`ArenaPaint`) whose
/// camera follows the unit on turn,
/// keeping it in the middle of what the
/// panels over it leave clear (`clear`).
/// A drag from that unit or its ghost
/// moves the ghost; any other pans. A tap
/// picks what's there (`Fight.tap`);
/// held, it opens the card of the unit
/// there (`ArenaTouch`). A pinch zooms
/// (`Fight.zoom`).
struct ArenaView: View {
  let fight: Fight
  /// Where the arena is clear on the
  /// screen: below the panels over its
  /// top (`top`, their bottom edge) and
  /// above those over its foot (`bottom`,
  /// their top edge), in points from the
  /// screen's top.
  let clear: (top: Double, bottom: Double)
  @Environment(\.stillArena)
  private var still
  @Environment(\.arenaProbe)
  private var probe
  @State private var player = BattlePlayer()
  @State private var scene: SKScene
  /// The finger on the arena, if one is.
  @State private var touch: ArenaTouch?
  /// The zoom as a pinch began, while
  /// one goes on: forgotten as it ends or
  /// is cancelled.
  @GestureState private var pinched:
    Double?
  /// How far down the screen the arena's
  /// centre was last kept
  /// (`ArenaCamera.Anchor`).
  @State private var kept: ArenaCamera.Kept

  init(
    fight: Fight,
    clear: (top: Double, bottom: Double)
  ) {
    self.fight = fight
    self.clear = clear
    _scene = State(
      initialValue: ArenaPaint.scene()
    )
    _touch = State(initialValue: nil)
    _pinched = GestureState(
      initialValue: nil
    )
    _kept = State(
      initialValue: ArenaCamera.Kept(
        spot: nil, held: false
      )
    )
  }

  var body: some View {
    GeometryReader { space in
      let area = clearArea(in: space)
      let anchor = ArenaCamera.Anchor(
        top: area.minY,
        bottom: area.maxY,
        holds: fight.holdsArena,
        turn: fight.turnKey
      )
      arena(
        in: space,
        area: area,
        middle: anchor.middle(kept)
      )
      .onChange(
        of: anchor, initial: true
      ) { old, now in
        kept = now.keep(kept, after: old)
      }
    }
  }

  /// The arena in `space`, through the
  /// clear `area`, its centre drawn
  /// `middle` points down the view.
  private func arena(
    in space: GeometryProxy,
    area: CGRect,
    middle: Double
  ) -> some View {
    let camera = ArenaCamera(
      fight.battle.arena,
      size: area.size,
      zoom: fight.zoom,
      down: middle - area.minY
    )
    let centre = camera.clamp(fight.centre)
    return field(ArenaPaint.Shown(
      drawing: fight.drawing,
      centre: centre,
      shift: space.size.height / 2 - middle,
      zoom: fight.zoom,
      window: BattleWindow(
        width: area.width / fight.zoom,
        above: (middle - area.minY)
          / fight.zoom,
        below: (area.maxY - middle)
          / fight.zoom
      ),
      manual: fight.panned != nil
    ))
    .contentShape(.rect)
    .gesture(drag(camera, in: area))
    .simultaneousGesture(pinch)
    .accessibilityElement()
    .accessibilityLabel("Arena")
    .accessibilityValue(Text(
      verbatim: probe ? ArenaScale.says(
        centre: (centre.x, centre.y),
        area: area,
        zoom: fight.zoom,
        down: middle - area.minY
      ) : ""
    ))
    .accessibilityAddTraits(.isButton)
    .testID("arena")
  }

  /// The part of the view `space` the
  /// panels leave clear.
  private func clearArea(
    in space: GeometryProxy
  ) -> CGRect {
    let frame = space.frame(in: .global)
    return ArenaCamera.area(
      of: space.size,
      top: clear.top - frame.minY,
      bottom: frame.maxY - clear.bottom
    )
  }

  /// The scene showing `shown`; for
  /// snapshots, a still placeholder.
  @ViewBuilder
  private func field(
    _ shown: ArenaPaint.Shown
  ) -> some View {
    if still {
      Rectangle().fill(Color(
        .secondarySystemGroupedBackground
      ))
    } else {
      SpriteView(scene: scene)
        .allowsHitTesting(false)
        .onChange(of: shown, initial: true) {
          ArenaPaint.paint(
            scene, shown, player: player
          )
        }
    }
  }

  /// A finger on the arena, through
  /// `camera` onto the clear `area`:
  /// passed on as it moves and when it
  /// lifts.
  private func drag(
    _ camera: ArenaCamera,
    in area: CGRect
  ) -> some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { value in
        var down = touch ?? ArenaTouch(
          at: ArenaCamera.local(
            area, value.startLocation
          ),
          time: value.time,
          camera: ArenaCamera(
            camera, wide: player.wide
          ),
          fight: fight,
          visible: player.visible
        )
        down.moved(
          to: ArenaCamera.local(
            area, value.location
          ),
          by: value.translation,
          on: fight
        )
        touch = down
      }
      .onEnded { value in
        touch?.lifted(
          at: ArenaCamera.local(
            area, value.location
          ),
          by: value.translation,
          time: value.time,
          on: fight
        )
        touch = nil
      }
  }

  /// Two fingers pinching zoom the arena
  /// in and out, from the zoom they
  /// started at.
  private var pinch: some Gesture {
    MagnifyGesture()
      .updating($pinched) { pinch, from, _ in
        let start = from ?? fight.zoom
        from = start
        fight.zoom = ArenaCamera.zoomed(
          start, by: pinch.magnification
        )
      }
  }
}
