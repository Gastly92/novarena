import RuleSteward
import SwiftUI

/// The arena's patches of ground, under
/// everything else: mud brown, fire
/// orange, raised ground indigo.
struct GroundView: View {
  let grounds: [Ground]
  let map: ArenaMap

  init(grounds: [Ground], map: ArenaMap) {
    self.grounds = grounds
    self.map = map
  }

  var body: some View {
    ForEach(
      Array(grounds.enumerated()),
      id: \.offset
    ) {
      patch($0.element)
    }
  }

  /// One patch, filled.
  private func patch(
    _ ground: Ground
  ) -> some View {
    Rectangle()
      .fill(ground.footing.color)
      .opacity(0.5)
      .frame(
        width: map.points(ground.width),
        height: map.points(ground.height)
      )
      .position(
        map.location(of: Point(
          x: ground.x + ground.width / 2,
          y: ground.y + ground.height / 2
        ))
      )
  }
}

extension Footing {
  /// The color it's drawn in.
  var color: Color {
    switch self {
    case .rough:
      .brown
    case .burning:
      .orange
    case .raised:
      .indigo
    }
  }
}
