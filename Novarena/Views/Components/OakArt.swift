import ArenaArt
import RuleSteward
import SwiftUI

extension BattleUnit {
  @MainActor
  var sheet: UIImage? {
    ArtCatalog.portrait(unit.contentID)
  }

  /// Keep the turn label and its actions
  /// underneath the decorative artwork.
  @MainActor
  @ViewBuilder
  func portrait(
    size: CGFloat, tight: Bool
  ) -> some View {
    if let sheet {
      let zoom = tight ? 1.42 : 1.08
      let lift = tight ? 0.16 : 0.04
      let dash: [CGFloat] = side == .party
        ? [] : [4, 2]
      Circle()
        .fill(side.color)
        .frame(width: size, height: size)
        .overlay {
          UnitArt(
            sheet: sheet,
            size: size,
            shield: false
          )
            .scaleEffect(zoom)
            .offset(y: size * lift)
            .clipShape(Circle())
            .scaleEffect(0.88)
        }
        .overlay {
          Circle()
            .strokeBorder(
              .white,
              style: StrokeStyle(
                lineWidth: 1.5,
                dash: dash
              )
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
  }
}

/// Two square cells on the approved
/// sheet. Clip before zooming so the
/// adjacent pose never enters the frame.
struct UnitArt: View {
  let sheet: UIImage
  let size: CGFloat
  let shield: Bool

  var body: some View {
    Image(uiImage: sheet)
      .resizable()
      .frame(width: 2 * size, height: size)
      .frame(
        width: size,
        height: size,
        alignment: shield
          ? .trailing : .leading
      )
      .clipped()
      .accessibilityHidden(true)
  }
}
