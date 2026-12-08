import RuleSteward
import SpriteKit
import SwiftUI

/// The pieces of the arena `ArenaPaint`
/// draws, a node each.
extension ArenaPaint {
  /// The floor, rounded at both ends.
  static func track(
    _ drawing: ArenaDrawing
  ) -> SKShapeNode {
    let box = ArenaDrawing.Box(
      x: 0,
      y: 0,
      width: drawing.width,
      height: drawing.height
    )
    let bend = length(drawing.height) / 2
    return filled(
      CGPath(
        roundedRect: rect(box),
        cornerWidth: bend,
        cornerHeight: bend,
        transform: nil
      ),
      .secondarySystemGroupedBackground
    )
  }

  /// A patch of ground, filled; a tower
  /// with ladders at both ends.
  static func ground(
    _ patch: ArenaDrawing.Patch
  ) -> SKShapeNode {
    let area = rect(patch.box)
    let node = filled(
      CGPath(rect: area, transform: nil),
      patch.footing.color
        .withAlphaComponent(0.5)
    )
    if case .tower = patch.footing {
      node.addChild(ladders(area))
    }
    return node
  }

  /// Three rungs at each end of `area`.
  private static func ladders(
    _ area: CGRect
  ) -> SKShapeNode {
    let path = CGMutablePath()
    let rung = length(4)
    let step = length(10)
    let tall = length(50)
    let bottom = area.midY - tall / 2
    let starts = [
      area.minX,
      area.maxX - 2 * step - rung,
    ]
    for start in starts {
      for index in 0..<3 {
        path.addRect(CGRect(
          x: start + Double(index) * step,
          y: bottom,
          width: rung,
          height: tall
        ))
      }
    }
    return filled(path, .label)
  }

  /// A unit's zone: red for harm, green
  /// for heals; outlined solid for a foe,
  /// dashed for the party.
  static func circle(
    _ zone: Zone
  ) -> SKShapeNode {
    let path = disc(
      zone.center, zone.radius
    )
    let color: UIColor = zone.heals
      ? .systemGreen : .systemRed
    let node = filled(
      path, color.withAlphaComponent(0.12)
    )
    let edge = color.withAlphaComponent(0.5)
    if zone.side == .party {
      node.addChild(
        dashed(path, edge, width: 1)
      )
    } else {
      node.strokeColor = edge
      node.lineWidth = 1
    }
    return node
  }

  /// A wall, fainter as it wears down.
  static func wall(
    _ block: ArenaDrawing.Block
  ) -> SKShapeNode {
    let left = Double(block.left) / 100
    return filled(
      CGPath(
        rect: rect(block.box),
        transform: nil
      ),
      .systemGray3.withAlphaComponent(
        0.4 + 0.6 * left
      )
    )
  }

  /// Where the unit on turn can still
  /// walk to and stop, shaded spot by
  /// spot.
  static func range(
    _ drawing: ArenaDrawing
  ) -> SKShapeNode {
    let path = CGMutablePath()
    let side = length(drawing.cell)
    for spot in drawing.range {
      let middle = point(spot)
      path.addRect(CGRect(
        x: middle.x - side / 2,
        y: middle.y - side / 2,
        width: side,
        height: side
      ))
    }
    return filled(
      path,
      .systemBlue.withAlphaComponent(0.12)
    )
  }

  /// A unit's circle, its ring and its
  /// initial; faded once knocked out.
  static func unit(
    _ token: ArenaDrawing.Token
  ) -> SKShapeNode {
    let path = disc(
      token.place, token.radius
    )
    let node = filled(
      path,
      token.isUp
        ? UIColor(token.side.color)
        : .systemGray
    )
    node.alpha = token.isUp ? 1 : 0.4
    if let mark = token.mark {
      node.addChild(ring(mark, path))
    }
    node.addChild(initial(token))
    return node
  }

  /// The ring round a token: orange where
  /// the skill reaches, dashed red on a
  /// target out of reach, plain on the
  /// unit on turn.
  static func ring(
    _ mark: ArenaDrawing.Mark,
    _ path: CGPath
  ) -> SKShapeNode {
    switch mark {
    case .reach:
      stroked(path, .systemOrange, 3)
    case .missed:
      dashed(path, .systemRed, width: 3)
    case .turn:
      stroked(path, .label, 2)
    }
  }

  /// A solid outline of `path`.
  private static func stroked(
    _ path: CGPath,
    _ color: UIColor,
    _ width: Double
  ) -> SKShapeNode {
    let node = SKShapeNode(path: path)
    node.strokeColor = color
    node.lineWidth = width
    return node
  }

  /// A token's initial, white and bold,
  /// turned back upright.
  private static func initial(
    _ token: ArenaDrawing.Token
  ) -> SKLabelNode {
    let label = SKLabelNode()
    label.attributedText = .init(
      string: token.initial,
      attributes: [
        .font: bold,
        .foregroundColor: UIColor.white,
      ]
    )
    label.verticalAlignmentMode = .center
    label.horizontalAlignmentMode = .center
    label.position = point(token.place)
    label.zRotation = -quarter
    return label
  }

  /// The initials' font.
  private static var bold: UIFont {
    let font = UIFont.preferredFont(
      forTextStyle: .caption2
    )
    let traits = font.fontDescriptor
      .withSymbolicTraits(.traitBold)
    return traits.map {
      UIFont(descriptor: $0, size: 0)
    } ?? font
  }

  /// The planned move: a dashed line along
  /// the walk there, and a dashed circle
  /// the unit's size.
  static func walk(
    _ ghost: ArenaDrawing.Ghost
  ) -> SKShapeNode {
    let line = CGMutablePath()
    line.addLines(
      between: ghost.route.map(point)
    )
    let node = dashed(
      line, .secondaryLabel, width: 2
    )
    node.addChild(dashed(
      disc(ghost.spot, ghost.radius),
      UIColor(ghost.side.color),
      width: 2
    ))
    return node
  }

  /// How far the picked skill reaches, a
  /// dashed ring.
  static func ring(
    _ reach: ArenaDrawing.Ring
  ) -> SKShapeNode {
    dashed(
      disc(reach.center, reach.radius),
      .systemOrange,
      width: 1.5,
      dash: [6, 4]
    )
  }
}
