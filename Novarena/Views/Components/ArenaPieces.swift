import ArenaArt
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
  /// walk to and stop: shaded inside one
  /// smooth outline, edged (from 0.0.38:
  /// moving could use work; D2), holes
  /// left where walls and units stand.
  static func range(
    _ drawing: ArenaDrawing
  ) -> SKShapeNode {
    let path = CGMutablePath()
    let scale = ArenaScale.points
    for loop in drawing.outline {
      path.addLines(between: loop.map {
        CGPoint(
          x: $0.x * scale,
          y: -$0.y * scale
        )
      })
      path.closeSubpath()
    }
    let node = filled(
      path,
      .systemBlue.withAlphaComponent(0.14)
    )
    node.strokeColor = .systemBlue
      .withAlphaComponent(0.7)
    node.lineWidth = 2
    return node
  }

  /// A unit's circle on the floor, its
  /// ring, and, up, the arrow of the way
  /// it faces (D4); faded once knocked
  /// out; rimmed red while exposed.
  static func base(
    _ token: ArenaDrawing.Token
  ) -> SKShapeNode {
    let path = disc(
      token.place, token.radius
    )
    let node = filled(
      path,
      color(token).withAlphaComponent(0.35)
    )
    if let mark = token.mark {
      node.addChild(ring(mark, path))
    }
    if token.isUp {
      node.addChild(filled(
        arrow(token), color(token)
      ))
    }
    if token.exposed {
      node.addChild(stroked(
        disc(token.place, token.radius + 12),
        .systemRed,
        4
      ))
    }
    return node
  }

  /// A unit standing on its circle, a
  /// placeholder until sprites: a rounded
  /// block in its side's color, outlined
  /// as its ring is, with its initial;
  /// faded once knocked out, see-through
  /// where it `covers` another unit.
  static func figure(
    _ token: ArenaDrawing.Token,
    covers: Bool
  ) -> SKShapeNode {
    let size = ArenaCamera.body(
      radius: token.radius
    )
    let foot = placed(token.place)
    let box = CGRect(
      x: foot.x - size.width / 2,
      y: foot.y,
      width: size.width,
      height: size.height
    )
    let path = CGPath(
      roundedRect: box,
      cornerWidth: size.width / 3,
      cornerHeight: size.width / 3,
      transform: nil
    )
    let node = filled(path, color(token))
    if let mark = token.mark {
      node.addChild(ring(mark, path))
    }
    node.alpha = covers ? 0.55
      : token.isUp ? 1 : 0.4
    node.addChild(initial(
      token,
      at: CGPoint(
        x: box.midX,
        y: box.maxY - size.width / 2
      )
    ))
    return node
  }

  /// The target's diamond, floating a
  /// little over `token`'s figure: over
  /// its sprite's frame, if it's a
  /// `modeled`, else its placeholder.
  /// Gold, edged dark, like a marker
  /// over a picked character (0.0.54's
  /// notes). It goes on the unit's
  /// moving root, not its placeholder,
  /// which hides once a sprite shows
  /// (Dot's review).
  static func diamond(
    over token: ArenaDrawing.Token,
    modeled: Bool
  ) -> SKShapeNode {
    let size = ArenaCamera.body(
      radius: token.radius
    )
    let foot = placed(token.place)
    let sprite = BattlePlayer.headroom
    let top = modeled
      ? max(size.height, sprite)
      : size.height
    let half = max(8, size.width / 5)
    let tall = half * 1.5
    let mid = CGPoint(
      x: foot.x,
      y: foot.y + top + half * 2.4
    )
    let path = CGMutablePath()
    path.addLines(between: [
      CGPoint(x: mid.x, y: mid.y + tall),
      CGPoint(x: mid.x + half, y: mid.y),
      CGPoint(x: mid.x, y: mid.y - tall),
      CGPoint(x: mid.x - half, y: mid.y),
    ])
    path.closeSubpath()
    let node = filled(
      path, UIColor(Look.gold)
    )
    node.strokeColor = .black
      .withAlphaComponent(0.6)
    node.lineWidth = 1.5
    node.name = diamondName
    return node
  }

  /// The diamond's node name.
  static let diamondName = "target-diamond"

  /// A unit's color: its side's while
  /// it's up, grey once knocked out.
  private static func color(
    _ token: ArenaDrawing.Token
  ) -> UIColor {
    token.isUp
      ? UIColor(token.side.color)
      : .systemGray
  }

  /// The ring round a unit: orange where
  /// the skill reaches, dashed red on a
  /// target out of reach, gold on the
  /// unit picked, plain on the unit on
  /// turn.
  static func ring(
    _ mark: ArenaDrawing.Mark,
    _ path: CGPath
  ) -> SKShapeNode {
    switch mark {
    case .reach:
      stroked(path, .systemOrange, 3)
    case .missed:
      dashed(path, .systemRed, width: 3)
    case .picked:
      stroked(path, UIColor(Look.gold), 3)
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

  /// A unit's initial, white and bold, at
  /// `point`.
  private static func initial(
    _ token: ArenaDrawing.Token,
    at point: CGPoint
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
    label.position = point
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
  /// the walk there, a dashed circle the
  /// unit's size, and the arrow of the
  /// way it would end facing there.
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
    let color = UIColor(ghost.side.color)
    node.addChild(dashed(
      disc(ghost.spot, ghost.radius),
      color,
      width: 2
    ))
    node.addChild(filled(
      arrow(
        at: ghost.spot,
        radius: ghost.radius,
        facing: ghost.facing
      ),
      color.withAlphaComponent(0.6)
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
