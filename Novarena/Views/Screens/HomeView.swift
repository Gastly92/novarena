import SwiftUI

/// Title and menu share the same sky.
struct HomeView: View {
  let defaults: UserDefaults
  @State private var fight: Fight?
  @State private var title: Bool
  @State private var glow = false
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
        entrance
      } else {
        menu
          .transition(
            .opacity.combined(
              with: .move(edge: .bottom)
            )
          )
      }
    }
    .background {
      Image(decorative: "Spire")
        .resizable()
        .scaledToFill()
        .scaleEffect(title ? 1 : 1.06)
        .overlay {
          LinearGradient(
            colors: [
              .clear,
              .black.opacity(
                title ? 0 : 0.9
              ),
            ],
            startPoint: .center,
            endPoint: .bottom
          )
        }
        .ignoresSafeArea()
    }
    .onAppear { glow = true }
    .opens($fight)
    .testID(title ? "enter" : "home")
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

  private var star: some View {
    Image(systemName: "sparkle")
      .font(.title)
      .foregroundStyle(.white)
      .shadow(color: Look.gold, radius: 6)
      .scaleEffect(glow ? 1 : 0.65)
      .rotationEffect(
        .degrees(glow ? 0 : -45)
      )
      .overlay {
        Circle().stroke(Look.gold)
          .frame(width: 48, height: 48)
          .opacity(glow ? 0.4 : 1)
      }
      .animation(pulse, value: glow)
      .accessibilityHidden(true)
  }

  private var pulse: Animation? {
    let beat = Animation
      .easeInOut(duration: 1.875)
      .repeatForever()
    return motion ? beat : nil
  }

  private var entrance: some View {
    Button {
      music?.enter()
      withAnimation(motion ? .smooth : nil) {
        title = false
      }
    } label: {
      Text("Tap to enter")
        .font(.headline)
        .tracking(2)
        .foregroundStyle(.white)
        .opacity(glow ? 1 : 0.65)
        .animation(pulse, value: glow)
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
