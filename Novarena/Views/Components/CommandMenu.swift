import SwiftUI

/// The unit on turn's commands, in the
/// bottom right corner, one over the
/// other: Move and Skills open their
/// levels (`Fight.level`), Wait ends the
/// turn, Status opens its card. Their
/// icons share one column, so the words
/// line up.
struct CommandMenu: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    VStack(
      alignment: .leading, spacing: 10
    ) {
      Button(
        "Move", systemImage: "figure.walk"
      ) {
        fight.moving = true
      }
      .testID("move")
      Button(
        "Skills", systemImage: "sparkles"
      ) {
        fight.showsSkills = true
      }
      .testID("skills")
      Button(
        "Wait", systemImage: "hourglass"
      ) {
        fight.endTurn()
      }
      Button(
        "Status",
        systemImage: "person.text.rectangle"
      ) {
        fight.status()
      }
      .testID("status")
    }
    .buttonStyle(.borderless)
    .labelStyle(.column)
  }
}
