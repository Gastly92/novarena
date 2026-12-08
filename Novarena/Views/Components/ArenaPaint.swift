import RuleSteward
import SpriteKit
import UIKit

/// Draws the arena in a SpriteKit scene,
/// still in placeholder shapes, back to
/// front: the floor (the shape of a
/// running track), its ground, the zones
/// of units watched, the walls, the unit
/// on turn's range, the units, the
/// planned move and the skill's reach.
/// A camera shows the spot the fight
/// centres on. The whole arena is turned
/// a quarter turn counter-clockwise
/// (`ArenaCamera`), its letters turned
/// back upright. What to draw comes from the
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
    _ shown: Shown
  ) {
    let middle = turned(point(shown.centre))
    scene.camera?.position = CGPoint(
      x: middle.x,
      y: middle.y - shown.shift
    )
    scene.childNode(withName: world)?
      .removeFromParent()
    let node = SKNode()
    node.name = world
    node.zRotation = quarter
    let drawing = shown.drawing
    node.addChild(track(drawing))
    for patch in drawing.patches {
      node.addChild(ground(patch))
    }
    for zone in drawing.zones {
      node.addChild(circle(zone))
    }
    for block in drawing.walls {
      node.addChild(wall(block))
    }
    node.addChild(range(drawing))
    for token in drawing.tokens {
      node.addChild(unit(token))
    }
    if let ghost = drawing.ghost {
      node.addChild(walk(ghost))
    }
    if let reach = drawing.reach {
      node.addChild(ring(reach))
    }
    scene.addChild(node)
  }

  /// The name of the node holding it all.
  private static let world = "world"

  /// A quarter turn counter-clockwise, in
  /// radians: how the arena is turned.
  static let quarter = Double.pi / 2

  /// `point` in the scene, turned with the
  /// arena a quarter turn
  /// counter-clockwise.
  static func turned(
    _ point: CGPoint
  ) -> CGPoint {
    CGPoint(x: -point.y, y: point.x)
  }

  /// Spot `spot` in the scene: x right, y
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
  /// fire orange, raised ground indigo.
  var color: UIColor {
    switch self {
    case .rough:
      .brown
    case .burning:
      .orange
    case .raised, .tower:
      .systemIndigo
    }
  }
}
