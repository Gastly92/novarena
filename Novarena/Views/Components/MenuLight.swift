import SwiftUI

extension HomeView {
  func light(
    _ name: LocalizedStringKey,
    below: Bool = false,
    orbit: Double? = nil
  ) -> some View {
    VStack(spacing: 0) {
      if !below {
        caption(name)
      }
      Circle()
        .stroke(Look.gold, lineWidth: 2)
        .frame(width: 32, height: 32)
        .shadow(color: Look.gold, radius: 5)
        .overlay {
          if let orbit {
            halo(orbit)
          }
        }
        .padding(6)
      if below {
        caption(name)
      }
    }
    .contentShape(.rect)
    .offset(y: below ? 22 : -22)
  }

  private func caption(
    _ name: LocalizedStringKey
  ) -> some View {
    Text(name)
      .font(
        .system(
          .caption,
          design: .serif,
          weight: .bold
        )
      )
      .foregroundStyle(
        LinearGradient(
          colors: [.white, Look.gold],
          startPoint: .top,
          endPoint: .bottom
        )
      )
      .shadow(color: .black, radius: 1)
      .shadow(color: .black, radius: 2)
      .shadow(color: Look.gold, radius: 5)
      .multilineTextAlignment(.center)
      .lineLimit(2)
      .minimumScaleFactor(0.6)
      .padding(4)
      .frame(width: 80, height: 44)
  }

  private func halo(
    _ seconds: Double
  ) -> some View {
    let phase = seconds
      .truncatingRemainder(dividingBy: 12)
    return Circle()
      .trim(from: 0.06, to: 0.44)
      .stroke(
        AngularGradient(
          colors: [
            .clear, Look.gold, .white
          ],
          center: .center,
          startAngle: .degrees(21.6),
          endAngle: .degrees(158.4)
        ),
        lineWidth: 2
      )
      .frame(width: 42, height: 42)
      .overlay {
        Circle()
          .fill(.white)
          .frame(width: 5, height: 5)
          .offset(x: 21)
          .rotationEffect(.degrees(158.4))
      }
      .shadow(color: Look.gold, radius: 3)
      .rotationEffect(.degrees(phase * 30))
      .allowsHitTesting(false)
  }
}
