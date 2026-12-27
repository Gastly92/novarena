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
  @Environment(\.dynamicTypeSize)
  private var typeSize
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

  private var largeText: Bool {
    typeSize.isAccessibilitySize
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
          .opacity(title ? 1 : 0)
          .padding(.top, 44)
          .accessibilityHidden(!title)
          .allowsHitTesting(false)
        Spacer()
      }
      if title {
        entrance(time, cue: cue)
          .transition(.opacity)
      } else if largeText {
        menu
      }
    }
    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity
    )
    .background {
      GeometryReader { proxy in
        arena(proxy.size, time, cue)
      }
      .ignoresSafeArea()
    }
  }
}

private extension HomeView {
  func arena(
    _ size: CGSize,
    _ time: Double,
    _ cue: TitleCue
  ) -> some View {
    let width = size.width
    let art = max(width, size.height / 2)
    let span = width * 2.24
    return ZStack {
      TitleBackdrop(
        title: true,
        cue: cue,
        time: title ? time : 0
      )
      .scaleEffect(title ? 1 : span / art)
      .offset(
        x: title ? 0 : -0.007 * span,
        y: title ? 0 : 0.31 * span
      )
      if !title {
        if largeText {
          Color.black.opacity(0.65)
        } else {
          lights(span)
            .transition(.opacity)
        }
      }
    }
    .frame(
      width: width, height: size.height
    )
    .clipped()
  }

  // Spire is twice as tall as wide.
  // Offsets from the camera center are
  // measured in scaled artwork widths.
  func lights(
    _ span: CGFloat
  ) -> some View {
    ZStack {
      Button(action: startFight) {
        light("Fight", below: true)
      }
      .offset(
        x: span * 0.046, y: -span * 0.012
      )
      destinations(span)
      Button {
        showTitle(true)
      } label: {
        light("Return to Title", below: true)
      }
      .offset(
        x: -span * 0.161, y: span * 0.035
      )
    }
    .buttonStyle(.plain)
  }

  @ViewBuilder
  func destinations(
    _ span: CGFloat
  ) -> some View {
    NavigationLink {
      picker
    } label: {
      light("Choose who fights")
    }
    .offset(
      x: span * 0.045, y: -span * 0.12
    )
    NavigationLink {
      PlaygroundView()
    } label: {
      light("Animation playground")
    }
    .offset(
      x: -span * 0.093, y: -span * 0.047
    )
    NavigationLink {
      SettingsView(defaults: defaults)
    } label: {
      light("Settings")
    }
    .offset(
      x: span * 0.16, y: -span * 0.093
    )
  }

  func light(
    _ name: LocalizedStringKey,
    below: Bool = false
  ) -> some View {
    VStack(spacing: 0) {
      if !below {
        caption(name)
      }
      Circle()
        .stroke(Look.gold, lineWidth: 2)
        .frame(width: 32, height: 32)
        .shadow(color: Look.gold, radius: 5)
        .padding(6)
      if below {
        caption(name)
      }
    }
    .contentShape(.rect)
    .offset(y: below ? 22 : -22)
  }

  func caption(
    _ name: LocalizedStringKey
  ) -> some View {
    Text(name)
      .font(.caption.bold())
      .foregroundStyle(.white)
      .multilineTextAlignment(.center)
      .lineLimit(2)
      .minimumScaleFactor(0.6)
      .padding(4)
      .background(
        .black.opacity(0.8),
        in: .rect(cornerRadius: 8)
      )
      .frame(width: 80, height: 44)
  }
}

private extension HomeView {
  func crest(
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

  var sky: Sky {
    .animation(
      minimumInterval: 1.0 / 30,
      paused: !motion
    )
  }

  func age(_ date: Date) -> Double {
    motion ? date.timeIntervalSince1970 : 0
  }

  func showTitle(_ show: Bool) {
    opened = nil
    music?.setMenu(!show)
    let zoom = Animation.easeInOut(
      duration: 0.4
    )
    withAnimation(motion ? zoom : nil) {
      title = show
    }
  }

  func entrance(
    _ time: Double, cue: TitleCue
  ) -> some View {
    Button {
      showTitle(false)
    } label: {
      Text("tap to enter")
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

  var menu: some View {
    choices
      .frame(
        maxHeight: .infinity,
        alignment: .bottom
      )
      .padding(.bottom)
  }

  func startFight() {
    let made = Lineup.random().fight(
      Settings(defaults)
    )
    fight = made.onMatchup()
  }

  var choices: some View {
    VStack(spacing: 12) {
      Button("Fight", action: startFight)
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
  var more: some View {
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
  var picker: some View {
    PickerView(
      defaults: defaults,
      lineup: .random()
    )
  }
}
