import SwiftUI

/// Title and menu share the same sky.
struct HomeView: View {
  typealias Sky = AnimationTimelineSchedule
  typealias Instant = ContinuousClock.Instant

  let defaults: UserDefaults
  @State private var fight: Fight?
  @State private var title: Bool
  @State private var opened: Instant?
  @State private var lastFrame: Int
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
    let now = ContinuousClock().now
    _opened = State(
      initialValue: title ? now : nil
    )
    _lastFrame = State(initialValue: 0)
  }

  private var motion: Bool {
    !still && !reduced
  }

  var body: some View {
    TimelineView(sky) { tick in
      let time = age(tick.date)
      let cue = TitleCue(
        frame: motion && opened != nil
          ? lastFrame : TitleIntro.end
      )
      scene(time, cue: cue)
        .onChange(
          of: tick.date,
          initial: true
        ) { _, _ in
          updateOpening()
        }
        .onChange(
          of: motion,
          initial: true
        ) { _, _ in
          updateOpening()
        }
    }
    .opens($fight)
    .testID(title ? "enter" : "home")
  }

  // Sample once per timeline tick, not
  // from the view's body. State changes
  // cannot move the reveal backwards.
  private func updateOpening() {
    guard let opened else {
      return
    }
    let elapsed = opened.duration(
      to: ContinuousClock().now
    ).components
    let seconds = Double(elapsed.seconds)
      + Double(elapsed.attoseconds) / 1e18
    let cue = TitleCue.resolve(
      audio: music?.introFrame,
      seconds: seconds,
      motion: motion,
      previous: lastFrame
    )
    lastFrame = cue.frame
    if cue.frame == TitleIntro.end {
      self.opened = nil
    }
  }

  private func scene(
    _ time: Double, cue: TitleCue
  ) -> some View {
    ZStack {
      VStack {
        crest(time)
          .scaleEffect(CGFloat(cue.scale))
          .opacity(cue.titleOpacity)
          .background {
            TitleFlare(cue: cue)
          }
          .scaleEffect(title ? 1 : 0.8)
          .padding(.top, title ? 44 : 4)
        Spacer()
      }
      if title {
        entrance(time, cue: cue)
          .transition(.opacity)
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
    .background {
      TitleBackdrop(
        title: title,
        cue: cue,
        time: time
      )
    }
  }

  private func crest(
    _ time: Double
  ) -> some View {
    VStack(spacing: 14) {
      TitleStar(time: time)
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

  private func showTitle(_ show: Bool) {
    opened = nil
    music?.setMenu(!show)
    withAnimation(motion ? .smooth : nil) {
      title = show
    }
  }

  private func entrance(
    _ time: Double, cue: TitleCue
  ) -> some View {
    Button {
      showTitle(false)
    } label: {
      Text("Tap to enter")
        .font(.headline)
        .tracking(2)
        .foregroundStyle(.white)
        .opacity(
          0.825 + 0.175 * cos(time * 1.68)
        )
        .opacity(cue.titleOpacity)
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
