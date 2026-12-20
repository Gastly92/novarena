import SwiftUI

/// How battles play: whether the party
/// plays itself and how fast, turns end
/// by themselves, foes' turns step, and
/// counterspells are asked. Kept in
/// `UserDefaults` (`Settings`), for the
/// next fight.
struct SettingsView: View {
  @AppStorage private var endsTurns: Bool
  @AppStorage private var stepsFoes: Bool
  @AppStorage private var counters: Answer
  @AppStorage private var autoParty: Bool
  @AppStorage private var music: Bool
  @AppStorage private var speed: Speed

  private typealias Answer = Settings.Answer
  private typealias Speed = Settings.Speed

  init(defaults: UserDefaults) {
    let start = Settings()
    _music = AppStorage(
      wrappedValue: true,
      "menuMusic",
      store: defaults
    )
    _endsTurns = AppStorage(
      wrappedValue: start.endsTurns,
      Settings.endsKey,
      store: defaults
    )
    _stepsFoes = AppStorage(
      wrappedValue: start.stepsFoes,
      Settings.stepsKey,
      store: defaults
    )
    _counters = AppStorage(
      wrappedValue: start.counters,
      Settings.countersKey,
      store: defaults
    )
    _autoParty = AppStorage(
      wrappedValue: start.autoParty,
      Settings.autoKey,
      store: defaults
    )
    _speed = AppStorage(
      wrappedValue: start.speed,
      Settings.speedKey,
      store: defaults
    )
  }

  var body: some View {
    Form {
      auto
      turns
      foes
      counterspells
      Toggle("Menu music", isOn: $music)
    }
    .scrollContentBackground(.hidden)
    .background(Look.ground)
    .navigationTitle("Settings")
  }

  /// Whether the party plays itself.
  private var auto: some View {
    Section {
      Toggle(
        "Units play themselves",
        isOn: $autoParty
      )
      Picker("Speed", selection: $speed) {
        ForEach(Speed.allCases, id: \.self) {
          Text($0.title).tag($0)
        }
      }
    } footer: {
      Text("""
        Your commander still waits for \
        you. Off, you play every unit's \
        turn by hand.
        """)
    }
  }

  /// Whether turns end by themselves.
  private var turns: some View {
    Section {
      Toggle(
        "End turns by themselves",
        isOn: $endsTurns
      )
    } footer: {
      Text("""
        Once a unit has no skill it can use \
        and no movement left.
        """)
    }
  }

  /// Whether foes' turns step.
  private var foes: some View {
    Section {
      Toggle(
        "Foes' turns a step at a time",
        isOn: $stepsFoes
      )
    } footer: {
      Text("""
        Playing by hand. Off, they play \
        straight through to your turn.
        """)
    }
  }

  /// Whether to counter foes' spells.
  private var counterspells: some View {
    Section {
      Picker(
        "Counterspells",
        selection: $counters
      ) {
        Text("Ask").tag(Answer.ask)
        Text("Always").tag(Answer.always)
        Text("Never").tag(Answer.never)
      }
    } footer: {
      Text("""
        When a unit can counter a foe's \
        spell: ask each time, or always or \
        never counter.
        """)
    }
  }
}
