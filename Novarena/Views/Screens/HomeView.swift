import SwiftUI

/// Title and menu share the same sky.
struct HomeView: View {
  typealias Sky = AnimationTimelineSchedule

  let defaults: UserDefaults
  @State private var fight: Fight?
  @State private var title: Bool
  @Environment(\.soundtrack)
  private var music
  @Environment(\.stillBlink)
  private var still
  @Environment(\.accessibilityReduceMotion)
  private var reduced
  @ScaledMetric private var size = 54.0

  init(
    defaults: UserDefaults,
    title: Bool = false
  ) {
    self.defaults = defaults
    _title = State(initialValue: title)
  }

  private var motion: Bool {
    !still && !reduced
  }

  var body: some View {
    ZStack {
      VStack {
        crest
          .scaleEffect(title ? 1 : 0.8)
          .padding(.top, title ? 44 : 4)
        Spacer()
      }
      if title {
        entrance.transition(.opacity)
      } else {
        menu
          .transition(
            .opacity.combined(
              with: .move(edge: .bottom)
            )
          )
      }
    }
    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity
    )
    .background { backdrop }
    .opens($fight)
    .testID(title ? "enter" : "home")
  }

  /// Size the art and shade together,
  /// including the home indicator inset.
  /// Only the shade changes on entry.
  private var backdrop: some View {
    GeometryReader { space in
      Image(decorative: "Spire")
        .resizable()
        .scaledToFill()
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
    }
    .ignoresSafeArea()
  }

  private var crest: some View {
    VStack(spacing: 14) {
      star
      Text("Novarena")
        .font(
          .system(
            size: size,
            weight: .bold,
            design: .serif
          )
        )
        .tracking(3)
        .foregroundStyle(
          LinearGradient(
            colors: [.white, Look.gold],
            startPoint: .top,
            endPoint: .bottom
          )
        )
        .lineLimit(1)
        .minimumScaleFactor(0.35)
        .shadow(radius: 5)
    }
    .padding(.horizontal)
  }

  private var sky: Sky {
    .animation(
      minimumInterval: 1.0 / 30,
      paused: !motion
    )
  }

  private func age(_ date: Date) -> Double {
    motion ? date.timeIntervalSince1970 : 0
  }

  private var star: some View {
    TimelineView(sky) { tick in
      let time = age(tick.date)
      let phase = time
        .truncatingRemainder(dividingBy: 24)
      Image(systemName: "sparkle")
        .font(.title)
        .foregroundStyle(.white)
        .shadow(color: Look.gold, radius: 6)
        .opacity(0.85 + 0.15 * cos(time * 2))
        .overlay { orbit }
        .rotationEffect(.degrees(phase * 15))
    }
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

  private func showTitle(_ show: Bool) {
    music?.setMenu(!show)
    withAnimation(motion ? .smooth : nil) {
      title = show
    }
  }

  private var entrance: some View {
    Button {
      showTitle(false)
    } label: {
      TimelineView(sky) { tick in
        let time = age(tick.date)
        Text("Tap to enter")
          .font(.headline)
          .tracking(2)
          .foregroundStyle(.white)
          .opacity(
            0.825 + 0.175 * cos(time * 1.68)
          )
      }
      .padding(.bottom, 54)
      .fullWidth()
      .frame(
        maxHeight: .infinity,
        alignment: .bottom
      )
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
  }

  private var menu: some View {
    choices
      .frame(
        maxHeight: .infinity,
        alignment: .bottom
      )
      .padding(.bottom)
  }

  private var choices: some View {
    VStack(spacing: 12) {
      Button("Fight") {
        let made = Lineup.random().fight(
          Settings(defaults)
        )
        fight = made.onMatchup()
      }
      .buttonStyle(.gameMain)
      .padding(.top)
      more
      Button("Return to Title") {
        showTitle(true)
      }
      .font(.headline)
      .foregroundStyle(Look.gold)
      .padding(.vertical, 10)
    }
    .padding()
    .fullWidth()
  }

  /// Choosing who fights, and the
  /// settings.
  private var more: some View {
    Group {
      NavigationLink("Choose who fights") {
        picker
      }
      NavigationLink(
        "Animation playground"
      ) {
        PlaygroundView()
      }
      NavigationLink("Settings") {
        SettingsView(defaults: defaults)
      }
    }
    .buttonStyle(.game)
  }

  /// Choosing who fights, three a side at
  /// random to start.
  private var picker: some View {
    PickerView(
      defaults: defaults,
      lineup: .random()
    )
  }
}
