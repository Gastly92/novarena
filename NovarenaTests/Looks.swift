@testable import Novarena
import SwiftUI
import TestSupport

/// A picture of a screen in the look the
/// game sets (`Look.scheme`, not the
/// phone's light or dark), compared with
/// the committed images in `__Snapshots__/`
/// next to the test file. A screen that
/// looks different fails until its images
/// are recorded again (see RULES.md).
///
/// Pictures are drawn in the app's window:
/// iOS 26's glass bars only show their real
/// colors there (offscreen, small titles
/// came out white on white).
@MainActor
enum Looks {
  /// An iPhone 13-sized screen.
  private static let phone =
    SwiftUISnapshotLayout.device(
      config: .iPhone13
    )

  /// The traits: the game's look, at 2x
  /// scale, which keeps the images small
  /// but readable.
  private static let look = traits(
    Look.scheme == .dark ? .dark : .light
  )

  /// sRGB color: in the app's window images
  /// are otherwise wide color (Display P3),
  /// which compares unreliably once saved.
  /// The text size is always set: left
  /// unset, sizes scaled with text (like
  /// @ScaledMetric) drift from the standard
  /// size. No large text sizes (owner's
  /// call, from 0.0.32: sprites will
  /// replace these screens).
  private static func traits(
    _ style: UIUserInterfaceStyle
  ) -> UITraitCollection {
    UITraitCollection {
      $0.userInterfaceStyle = style
      $0.displayScale = 2
      $0.displayGamut = .SRGB
      $0.preferredContentSizeCategory =
        .large
    }
  }

  /// Compares `view` with its image, named
  /// `name`. The source location
  /// arguments place the images next to the
  /// calling test.
  static func check(
    _ view: some View,
    named name: String,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line,
    column: UInt = #column
  ) {
    // Nearly every pixel must match:
    // 0.01% (~130 on a phone) may differ,
    // as runners now and then draw up to
    // ~36 pixels a shade off. 1% (0.99)
    // let a changed date format pass.
    assertSnapshot(
      of: view,
      as: .image(
        drawHierarchyInKeyWindow: true,
        precision: 0.9999,
        perceptualPrecision: 0.98,
        layout: phone,
        traits: look
      ),
      named: name,
      fileID: fileID,
      file: file,
      testName: testName,
      line: line,
      column: column
    )
  }
}
