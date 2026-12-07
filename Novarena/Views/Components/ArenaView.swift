import RuleSteward
import SpriteKit
import SwiftUI

/// The arena from above, at one scale
/// (`ArenaScale`), filling its space: a
/// SpriteKit scene (`ArenaPaint`) whose
/// camera follows the unit on turn. A
/// drag from that unit or its ghost moves
/// the ghost; any other pans. A tap picks
/// what's there (`Fight.tap`); held, it
/// opens the card of the unit there
/// (`ArenaTouch`).
struct ArenaView: View {
  let fight: Fight
  @Environment(\.stillArena)
  private var still
  @Environment(\.arenaProbe)
  private var probe
  @State private var scene: SKScene
  /// The finger on the arena, if one is.
  @State private var touch: ArenaTouch?

  init(fight: Fight) {
    self.fight = fight
    _scene = State(
      initialValue: ArenaPaint.scene()
    )
    _touch = State(initialValue: nil)
  }

  var body: some View {
    GeometryReader { space in
      let camera = ArenaCamera(
        fight.battle.arena,
        size: space.size
      )
      let centre = camera.clamp(
        fight.centre
      )
      field(ArenaPaint.Shown(
        drawing: fight.drawing,
        centre: centre
      ))
      .contentShape(.rect)
      .gesture(drag(camera))
      .accessibilityElement()
      .accessibilityLabel("Arena")
      .accessibilityValue(Text(
        verbatim: probe ? ArenaScale.says(
          centre: (centre.x, centre.y)
        ) : ""
      ))
      .accessibilityAddTraits(.isButton)
      .testID("arena")
    }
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
          ArenaPaint.paint(scene, shown)
        }
    }
  }

  /// A finger on the arena, through
  /// `camera`: passed on as it moves and
  /// when it lifts.
  private func drag(
    _ camera: ArenaCamera
  ) -> some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { value in
        var down = touch ?? ArenaTouch(
          at: value.startLocation,
          time: value.time,
          camera: camera,
          fight: fight
        )
        down.moved(
          to: value.location,
          by: value.translation,
          on: fight
        )
        touch = down
      }
      .onEnded { value in
        touch?.lifted(
          at: value.location,
          by: value.translation,
          time: value.time,
          on: fight
        )
        touch = nil
      }
  }
}
