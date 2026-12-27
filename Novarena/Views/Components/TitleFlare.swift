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

/// Size the art and shade together,
/// including the home indicator inset.
struct TitleBackdrop: View {
  let title: Bool
  let cue: TitleCue
  let time: Double

  init(
    title: Bool,
    cue: TitleCue,
    time: Double
  ) {
    self.title = title
    self.cue = cue
    self.time = time
  }

  var body: some View {
    GeometryReader { space in
      backdrop(space.size)
        .frame(
          width: space.size.width,
          height: space.size.height
        )
        .clipped()
        .overlay {
          LinearGradient(
            colors: [.clear, .black],
            startPoint: .center,
            endPoint: .bottom
          )
          .opacity(title ? 0 : 0.9)
        }
        .overlay {
          Color.black.opacity(cue.shade)
        }
    }
    .ignoresSafeArea()
  }

  @ViewBuilder
  private func backdrop(_ size: CGSize)
    -> some View {
    if time == 0 || !title {
      Image(decorative: "Spire")
        .resizable()
        .scaledToFill()
    } else {
      artwork(size)
    }
  }

  // Apply motion before cropping, so the
  // mask stays aligned on every phone.
  private func artwork(_ size: CGSize)
    -> some View {
    let width = max(
      size.width, size.height / 2
    )
    let phase = time
      .truncatingRemainder(dividingBy: 6)
      * .pi
    let effect = ShaderLibrary.lookout(
      .float2(width, width * 2),
      .image(Image(decorative: "Lookout")),
      .float(cue.zoom),
      .float(cue.slide),
      .float(phase)
    )
    return Image(decorative: "Spire")
      .resizable()
      .frame(width: width, height: width * 2)
      .layerEffect(
        effect,
        maxSampleOffset: CGSize(
          width: width * 0.5,
          height: width * 1.5
        )
      )
  }
}

/// The rotating star above the title.
struct TitleStar: View {
  let time: Double

  init(time: Double) {
    self.time = time
  }

  var body: some View {
    let phase = time
      .truncatingRemainder(dividingBy: 24)
    Image(systemName: "sparkle")
      .font(.title)
      .foregroundStyle(.white)
      .shadow(color: Look.gold, radius: 6)
      .opacity(0.85 + 0.15 * cos(time * 2))
      .overlay { orbit }
      .rotationEffect(.degrees(phase * 15))
      .accessibilityHidden(true)
  }

  private var orbit: some View {
    Circle()
      .stroke(Look.gold.opacity(0.65))
      .frame(width: 48, height: 48)
      .overlay {
        ForEach(0..<5) { index in
          Circle()
            .fill(Look.gold)
            .frame(width: 3, height: 3)
            .opacity(1 - Double(index) / 5)
            .offset(y: -24)
            .rotationEffect(
              .degrees(-Double(index) * 12)
            )
        }
      }
  }
}
