import RuleSteward
import SwiftUI

/// A skill's Info, in place of the list
/// (0.0.54): its name, then its reach or
/// range, weight, whether it's a bonus,
/// its kind of damage and discipline
/// (from the rules, so `data-`
/// identifiers) and costs; then how it
/// meets each layer, what facing does and
/// what else it does. It scrolls on its
/// own; reading it changes nothing.
struct SkillDetail: View {
  let ability: Ability
  /// Its unit's skills, to name those
  /// sharing its bonus uses.
  let all: [Ability]
  /// The battle's now, for what a burn
  /// does.
  let intensity: Intensity

  init(
    ability: Ability,
    all: [Ability],
    intensity: Intensity
  ) {
    self.ability = ability
    self.all = all
    self.intensity = intensity
  }

  var body: some View {
    ScrollView {
      VStack(
        alignment: .leading, spacing: 10
      ) {
        Text(verbatim: ability.name)
          .font(.headline)
          .testID("data-info-name")
        facts
        lines(
          "Matchups", ability.matchupLines
        )
        lines(
          "Facing", [ability.facingLine]
        )
        lines(
          "Special effects",
          ability.effectLines(at: intensity)
        )
      }
      .fullWidth(.leading)
    }
    .testID("skill-info")
  }

  /// Its numbers, a fact a line.
  private var facts: some View {
    VStack(alignment: .leading, spacing: 4) {
      fact("Reach") {
        Text(ability.reachLabel)
      }
      fact("Weight") {
        Text(ability.weight.says)
      }
      fact("Action") {
        Text(ability.actionSays(among: all))
      }
      fact("Kind") {
        Text(verbatim: ability.kind.name)
          .testID("data-info-kind")
      }
      fact("Discipline") {
        Text(
          verbatim: ability.discipline.name
        )
        .testID("data-info-discipline")
      }
      fact("Cost") {
        Text(ability.costSays)
      }
    }
    .font(.subheadline)
  }

  /// One fact: its name in grey, then
  /// `value`.
  private func fact<Value: View>(
    _ name: LocalizedStringKey,
    @ViewBuilder value: () -> Value
  ) -> some View {
    HStack(alignment: .firstTextBaseline) {
      Text(name)
        .foregroundStyle(.secondary)
      Spacer(minLength: 12)
      value()
        .multilineTextAlignment(.trailing)
    }
  }

  /// A heading (`title`), then `said`, a
  /// line each.
  private func lines(
    _ title: LocalizedStringKey,
    _ said: [String]
  ) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(title)
        .font(.subheadline.bold())
      ForEach(said, id: \.self) {
        Text($0)
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
  }
}
