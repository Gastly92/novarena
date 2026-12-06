import SwiftUI

/// Views left to right at their natural
/// size, wrapping to a new row when the
/// next won't fit, rows top-aligned.
struct Flow: Layout {
  /// The gap between views, and between
  /// rows.
  let spacing: CGFloat

  init(spacing: CGFloat = 8) {
    self.spacing = spacing
  }

  func sizeThatFits(
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache _: inout ()
  ) -> CGSize {
    let all = frames(
      subviews,
      width: proposal.width ?? .infinity
    )
    return CGSize(
      width: all.map(\.maxX).max() ?? 0,
      height: all.map(\.maxY).max() ?? 0
    )
  }

  func placeSubviews(
    in bounds: CGRect,
    proposal _: ProposedViewSize,
    subviews: Subviews,
    cache _: inout ()
  ) {
    let all = frames(
      subviews, width: bounds.width
    )
    for (view, frame) in zip(subviews, all) {
      view.place(
        at: CGPoint(
          x: bounds.minX + frame.minX,
          y: bounds.minY + frame.minY
        ),
        proposal: ProposedViewSize(
          frame.size
        )
      )
    }
  }

  /// Where each view goes, from the top
  /// leading corner, in rows no wider
  /// than `width` (a view wider than that
  /// gets a row of its own).
  private func frames(
    _ subviews: Subviews,
    width: CGFloat
  ) -> [CGRect] {
    var frames: [CGRect] = []
    var spot = CGPoint.zero
    var tallest: CGFloat = 0
    for view in subviews {
      let size = view.sizeThatFits(
        .unspecified
      )
      if spot.x > 0,
        spot.x + size.width > width {
        spot = CGPoint(
          x: 0, y: spot.y + tallest + spacing
        )
        tallest = 0
      }
      frames.append(
        CGRect(origin: spot, size: size)
      )
      spot.x += size.width + spacing
      tallest = max(tallest, size.height)
    }
    return frames
  }
}
