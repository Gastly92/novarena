import SwiftUI

/// A brief ring and gathering gold
/// particles behind the existing crest.
struct TitleFlare: View {
  let cue: TitleCue

  init(cue: TitleCue) {
    self.cue = cue
  }

  var body: some View {
    ZStack {
      ring
      ForEach(0..<12) { index in
        particle(index)
      }
    }
    .frame(width: 220, height: 220)
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  private var ring: some View {
    Circle()
      .stroke(Look.gold, lineWidth: 2)
      .scaleEffect(CGFloat(cue.ringScale))
      .opacity(cue.ringOpacity)
  }

  private func particle(
    _ index: Int
  ) -> some View {
    Circle()
      .fill(Look.gold)
      .frame(width: 3, height: 3)
      .offset(y: -cue.particleDistance)
      .rotationEffect(.degrees(
        Double(index) * 30 + cue.rise * 24
      ))
      .opacity(cue.particleOpacity)
  }
}
