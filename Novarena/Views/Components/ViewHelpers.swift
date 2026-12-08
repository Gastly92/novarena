import SwiftUI

/// Told where a view's edge is on the
/// screen, in points from its top.
typealias EdgeReport =
  @MainActor (Double) -> Void

extension View {
  /// Lets text grow to as many lines as it
  /// needs instead of truncating, e.g. at
  /// large text sizes.
  func wrapsText() -> some View {
    fixedSize(
      horizontal: false, vertical: true
    )
  }

  /// The accessibility identifier UI tests
  /// find this view by.
  func testID(_ id: String) -> some View {
    accessibilityIdentifier(id)
  }

  /// Takes the full width, with the content
  /// placed by `alignment`.
  func fullWidth(
    _ alignment: Alignment = .center
  ) -> some View {
    frame(
      maxWidth: .infinity,
      alignment: alignment
    )
  }

  /// A small panel over the arena in the
  /// game's look: padded, on dark stone
  /// edged in gold.
  func panel() -> some View {
    padding(10)
      .background(
        Look.stone.opacity(0.94),
        in: .rect(cornerRadius: 12)
      )
      .overlay {
        RoundedRectangle(cornerRadius: 12)
          .strokeBorder(
            Look.gold.opacity(0.5)
          )
      }
  }

  /// Tells `report` where this view's top
  /// edge is on the screen, as it changes.
  func topEdge(
    _ report: @escaping EdgeReport
  ) -> some View {
    onGeometryChange(for: Double.self) {
      $0.frame(in: .global).minY
    } action: {
      report($0)
    }
  }

  /// Tells `report` where this view's
  /// bottom edge is on the screen, as it
  /// changes.
  func bottomEdge(
    _ report: @escaping EdgeReport
  ) -> some View {
    onGeometryChange(for: Double.self) {
      $0.frame(in: .global).maxY
    } action: {
      report($0)
    }
  }
}
