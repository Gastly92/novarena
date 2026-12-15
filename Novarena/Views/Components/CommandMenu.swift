import SwiftUI

/// The unit on turn's commands, in the
/// bottom right corner: four round
/// buttons, two by two, each an icon
/// with its word under it (from 0.0.48's
/// feedback: a list of words read as one
/// box). Move and Skills open their
/// levels (`Fight.level`), Wait asks
/// which way to face as the turn ends
/// (D4), Status opens its card.
struct CommandMenu: View {
  let fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    Grid(
      horizontalSpacing: 12,
      verticalSpacing: 10
    ) {
      GridRow {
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
      }
      GridRow {
        Button(
          "Wait", systemImage: "hourglass"
        ) {
          fight.facing = true
        }
        Button(
          "Status",
          systemImage:
            "person.text.rectangle"
        ) {
          fight.status()
        }
        .testID("status")
      }
    }
    .buttonStyle(.borderless)
    .labelStyle(.round)
  }
}
