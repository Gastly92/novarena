@testable import Novarena
import SwiftUI
import XCTest

@MainActor
final class TitleBackdropTests: XCTestCase {
  func testCapeDuringReveal() throws {
    let hit = TitleIntro.hit
    let start = hit - TitleIntro.rate / 2
    for frame in [start, hit - 8000, hit] {
      let view = TitleBackdrop(
        title: true,
        cue: TitleCue(frame: frame),
        time: Double(frame)
          / Double(TitleIntro.rate)
      )
      .frame(width: 390, height: 844)
      let renderer = ImageRenderer(
        content: view
      )
      let image = try XCTUnwrap(
        renderer.uiImage
      )
      XCTAssertEqual(
        image.size,
        CGSize(width: 390, height: 844)
      )
    }
  }
}
