import SwiftUI

/// The game's own look (from 0.0.37's
/// feedback: games style their own panels
/// and buttons, and set light or dark
/// themselves, not from the phone): dark
/// stone panels edged in gold.
enum Look {
  /// Light or dark, set by the game, not
  /// the phone: dark on every screen for
  /// now.
  static let scheme = ColorScheme.dark
  /// The accent: buttons, edges and what's
  /// picked.
  static let gold = Color(
    red: 0.87, green: 0.7, blue: 0.38
  )
  /// A panel's fill.
  static let stone = Color(
    red: 0.13, green: 0.11, blue: 0.1
  )
  /// A button's fill.
  static let slate = Color(
    red: 0.25, green: 0.21, blue: 0.18
  )
  /// Behind screens other than the arena,
  /// and the arena around a panel open
  /// over it.
  static let ground = Color(
    red: 0.07, green: 0.06, blue: 0.05
  )
  /// Text on gold.
  static let ink = Color(
    red: 0.12, green: 0.09, blue: 0.05
  )
}

/// The game's button: slate edged in gold
/// with gold text, or gold with dark text
/// for the main thing to do; rounded, or
/// round for an icon alone. Dimmed while
/// it can't be pressed, and while pressed.
struct GameButton: ButtonStyle {
  /// Whether it's the main thing to do.
  let main: Bool
  /// Whether it's round (an icon alone).
  let round: Bool

  init(
    main: Bool = false,
    round: Bool = false
  ) {
    self.main = main
    self.round = round
  }

  func makeBody(
    configuration: Configuration
  ) -> some View {
    GameButtonFace(
      label: configuration.label,
      pressed: configuration.isPressed,
      main: main,
      round: round
    )
  }
}

/// What a `GameButton` draws.
private struct GameButtonFace: View {
  let label: ButtonStyleConfiguration.Label
  let pressed: Bool
  let main: Bool
  let round: Bool
  @Environment(\.isEnabled)
  private var enabled
  /// A round button's width and height,
  /// the same whatever its icon.
  @ScaledMetric private var side = 44.0

  init(
    label: ButtonStyleConfiguration.Label,
    pressed: Bool,
    main: Bool,
    round: Bool
  ) {
    self.label = label
    self.pressed = pressed
    self.main = main
    self.round = round
  }

  var body: some View {
    let shape = round
      ? AnyShape(.circle)
      : AnyShape(.rect(cornerRadius: 10))
    label
      .foregroundStyle(
        main ? Look.ink : Look.gold
      )
      .padding(.horizontal, round ? 0 : 14)
      .padding(.vertical, round ? 0 : 10)
      .frame(
        width: round ? side : nil,
        height: round ? side : nil
      )
      .background(
        main ? Look.gold : Look.slate,
        in: shape
      )
      .overlay {
        shape.stroke(
          Look.gold.opacity(0.6),
          lineWidth: 1
        )
      }
      .opacity(enabled ? 1 : 0.4)
      .opacity(pressed ? 0.7 : 1)
  }
}

extension ButtonStyle
where Self == GameButton {
  /// The game's button.
  static var game: GameButton {
    GameButton()
  }

  /// The game's button for the main thing
  /// to do.
  static var gameMain: GameButton {
    GameButton(main: true)
  }

  /// The game's round button, for an icon
  /// alone.
  static var gameRound: GameButton {
    GameButton(round: true)
  }
}

/// A label whose icon sits in a column of
/// one width, so a list of them lines its
/// titles up (from 0.0.41: Move, Skills,
/// Wait and Status each started at a
/// different place, their icons being of
/// different widths).
struct ColumnLabel: LabelStyle {
  func makeBody(
    configuration: Configuration
  ) -> some View {
    ColumnLabelFace(
      configuration: configuration
    )
  }
}

/// What a `ColumnLabel` draws.
private struct ColumnLabelFace: View {
  let configuration:
    LabelStyleConfiguration
  /// The icons' column, as wide as the
  /// widest of them.
  @ScaledMetric private var column = 30.0

  init(
    configuration: LabelStyleConfiguration
  ) {
    self.configuration = configuration
  }

  var body: some View {
    HStack(spacing: 10) {
      configuration.icon
        .frame(width: column)
      configuration.title
    }
  }
}

extension LabelStyle
where Self == ColumnLabel {
  /// A label with its icon in a column of
  /// one width.
  static var column: ColumnLabel {
    ColumnLabel()
  }
}

/// A label drawn as a round button: its
/// icon in a slate circle edged in gold,
/// its word small under it (from 0.0.49:
/// the commands as four round buttons).
struct RoundLabel: LabelStyle {
  func makeBody(
    configuration: Configuration
  ) -> some View {
    RoundLabelFace(
      configuration: configuration
    )
  }
}

/// What a `RoundLabel` draws.
private struct RoundLabelFace: View {
  let configuration:
    LabelStyleConfiguration
  /// The circle's width and height.
  @ScaledMetric private var side = 48.0

  init(
    configuration: LabelStyleConfiguration
  ) {
    self.configuration = configuration
  }

  var body: some View {
    VStack(spacing: 4) {
      configuration.icon
        .font(.title3)
        .frame(width: side, height: side)
        .background(
          Look.slate, in: .circle
        )
        .overlay {
          Circle().stroke(
            Look.gold.opacity(0.6),
            lineWidth: 1
          )
        }
      configuration.title
        .font(.caption)
    }
    .foregroundStyle(Look.gold)
  }
}

extension LabelStyle
where Self == RoundLabel {
  /// A label drawn as a round button.
  static var round: RoundLabel {
    RoundLabel()
  }
}
