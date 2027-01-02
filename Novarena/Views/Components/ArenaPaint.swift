import ArenaArt
import RuleSteward
import SpriteKit
import UIKit

/// Draws the arena in a SpriteKit scene,
/// with models and tokens, seen at a
/// slant (`ArenaScale`). On the floor,
/// back to front: the floor (the shape of
/// a running track), its ground, the
/// zones of units watched, the walls, the
/// unit on turn's range, the units'
/// circles, the planned move and the
/// skill's reach. Standing on it, the
/// units, back to front. A camera shows
/// the spot the fight centres on, at its
/// zoom. What to draw comes from the
/// fight (`ArenaDrawing`); this decides
/// nothing.
@MainActor
enum ArenaPaint {
  /// What a scene shows.
  struct Shown: Equatable {
    let drawing: ArenaDrawing
    /// The spot in the clear area's
    /// middle.
    let centre: Point
    /// How far below that the view's
    /// middle is, in points.
    let shift: Double
    /// How close it's seen.
    let zoom: Double
    let window: BattleWindow
    let manual: Bool
  }

  /// A scene for the arena, sized to its
  /// view, with a camera.
  static func scene() -> SKScene {
    let scene = SKScene(
      size: CGSize(width: 1, height: 1)
    )
    scene.scaleMode = .resizeFill
    scene.backgroundColor =
      .systemGroupedBackground
    let camera = SKCameraNode()
    scene.addChild(camera)
    scene.camera = camera
    return scene
  }

  /// Draws `shown` in `scene`, in place of
  /// what it showed.
  static func paint(
    _ scene: SKScene,
    _ shown: Shown,
    player: BattlePlayer = BattlePlayer()
  ) {
    player.direct(
      scene.camera,
      motion: shown.drawing.motion,
      view: BattlePlayer.Viewport(
        centre: placed(shown.centre),
        shift: shown.shift / shown.zoom,
        window: shown.window,
        manual: shown.manual,
        scale: 1 / shown.zoom
      )
    )
    scene.childNode(withName: world)?
      .removeFromParent()
    let node = SKNode()
    node.name = world
    let drawing = shown.drawing
    let bases = drawing.tokens.map(base)
    node.addChild(floor(drawing, bases))
    for token in standing(drawing) {
      let model = drawing.models[token.id]
      let piece = BattlePlayer.Piece(
        id: token.id,
        place: token.place,
        enemy: token.side == .foes,
        model: model,
        foot: placed(token.place),
        facing: token.facing,
        down: !token.isUp,
        head: height(
          of: token, modeled: model != nil
        )
      )
      let body = figure(
        token, covers: drawing.covers(token)
      )
      let root = player.attach(
        piece,
        body: body,
        base: bases[token.id],
        motion: drawing.motion
      )
      if token.targeted {
        root.addChild(diamond(
          over: token, modeled: model != nil
        ))
      }
      node.addChild(root)
    }
    scene.addChild(node)
  }

  /// The floor and what's drawn on it,
  /// turned an eighth of a turn
  /// counter-clockwise and squashed.
  private static func floor(
    _ drawing: ArenaDrawing,
    _ bases: [SKShapeNode]
  ) -> SKNode {
    let flat = SKNode()
    flat.zRotation = Double.pi / 4
    flat.addChild(track(drawing))
    for patch in drawing.patches {
      flat.addChild(ground(patch))
    }
    for zone in drawing.zones {
      flat.addChild(circle(zone))
    }
    for block in drawing.walls {
      flat.addChild(wall(block))
    }
    flat.addChild(range(drawing))
    for disc in bases {
      flat.addChild(disc)
    }
    if let ghost = drawing.ghost {
      flat.addChild(walk(ghost))
    }
    if let reach = drawing.reach {
      flat.addChild(ring(reach))
    }
    if let blast = drawing.blast {
      flat.addChild(area(blast))
    }
    if !drawing.shape.isEmpty {
      flat.addChild(area(drawing.shape))
    }
    let squashed = SKNode()
    squashed.yScale = ArenaScale.tilt
    squashed.addChild(flat)
    return squashed
  }

  /// The units, back to front: those
  /// higher on the screen first.
  private static func standing(
    _ drawing: ArenaDrawing
  ) -> [ArenaDrawing.Token] {
    drawing.tokens.sorted {
      placed($0.place).y
        > placed($1.place).y
    }
  }

  /// How far above its foot `token`'s
  /// figure reaches: its sprite's frame,
  /// if it's `modeled`, else its
  /// placeholder. Markers and numbers
  /// go over it.
  static func height(
    of token: ArenaDrawing.Token,
    modeled: Bool
  ) -> CGFloat {
    let size = ArenaCamera.body(
      radius: token.radius
    )
    let sprite = BattlePlayer.headroom
    return modeled
      ? max(size.height, sprite)
      : size.height
  }

  /// The name of the node holding it all.
  private static let world = "world"

  /// Where spot `spot` is drawn in the
  /// scene, seen at a slant: y up.
  static func placed(
    _ spot: Point
  ) -> CGPoint {
    let away = ArenaScale.offset(
      x: Double(spot.x),
      y: Double(spot.y),
      zoom: 1
    )
    return CGPoint(x: away.dx, y: -away.dy)
  }

  /// Spot `spot` on the floor, before
  /// it's turned and squashed: x right, y
  /// up, so the arena's y goes down.
  static func point(
    _ spot: Point
  ) -> CGPoint {
    CGPoint(
      x: length(spot.x),
      y: -length(spot.y)
    )
  }

  /// `centimetres` in points.
  static func length(
    _ centimetres: Int
  ) -> Double {
    Double(centimetres)
      * ArenaScale.points
  }

  /// `box` in the scene.
  static func rect(
    _ box: ArenaDrawing.Box
  ) -> CGRect {
    CGRect(
      x: length(box.x),
      y: -length(box.y + box.height),
      width: length(box.width),
      height: length(box.height)
    )
  }

  /// A filled shape with no outline.
  static func filled(
    _ path: CGPath,
    _ color: UIColor
  ) -> SKShapeNode {
    let node = SKShapeNode(path: path)
    node.fillColor = color
    node.lineWidth = 0
    return node
  }

  /// A dashed outline of `path`.
  static func dashed(
    _ path: CGPath,
    _ color: UIColor,
    width: Double,
    dash: [Double] = [4, 3]
  ) -> SKShapeNode {
    let node = SKShapeNode(
      path: path.copy(
        dashingWithPhase: 0,
        lengths: dash.map { CGFloat($0) }
      )
    )
    node.strokeColor = color
    node.lineWidth = width
    return node
  }

  /// A circle `radius` cm round
  /// `center`.
  static func disc(
    _ center: Point,
    _ radius: Int
  ) -> CGPath {
    let middle = point(center)
    let across = length(radius)
    return CGPath(
      ellipseIn: CGRect(
        x: middle.x - across,
        y: middle.y - across,
        width: 2 * across,
        height: 2 * across
      ),
      transform: nil
    )
  }
}

extension Footing {
  /// The color it's drawn in: mud brown,
  /// fire orange, raised ground indigo,
  /// plain ground (reeds, ash) green.
  var color: UIColor {
    switch self {
    case .rough:
      .brown
    case .burning:
      .orange
    case .raised, .tower:
      .systemIndigo
    case .plain:
      .systemGreen
    }
  }
}
