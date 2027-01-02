import RuleSteward
import SpriteKit

/// Where a skill aimed at a spot lands
/// (0.0.95), or a cone or a line
/// (0.0.96).
extension ArenaPaint {
  /// The planned skill's area: a shaded
  /// red disc with a rim, everyone
  /// whose circle it touches caught.
  static func area(
    _ blast: ArenaDrawing.Ring
  ) -> SKShapeNode {
    let node = filled(
      disc(blast.center, blast.radius),
      UIColor.systemRed
        .withAlphaComponent(0.25)
    )
    node.strokeColor = .systemRed
    node.lineWidth = 2
    return node
  }

  /// The planned cone or line: the same
  /// shade and rim, over its outline
  /// (`corners`, at least one).
  static func area(
    _ corners: [Point]
  ) -> SKShapeNode {
    let path = CGMutablePath()
    path.addLines(
      between: corners.map(point)
    )
    path.closeSubpath()
    let node = filled(
      path,
      UIColor.systemRed
        .withAlphaComponent(0.25)
    )
    node.strokeColor = .systemRed
    node.lineWidth = 2
    return node
  }
}
