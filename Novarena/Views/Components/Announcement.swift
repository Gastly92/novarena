import SwiftUI

/// What a played action is, said over
/// the arena's top as the view turns to
/// it (0.0.76's notes): "Ashka targets
/// Oswin with Brimstone Comet". Names
/// from the rules, so a `data-`
/// identifier.
struct Announcement: View {
  let line: String

  var body: some View {
    Text(verbatim: line)
      .font(.subheadline.weight(.semibold))
      .multilineTextAlignment(.center)
      .wrapsText()
      .testID("data-announce")
      .panel()
      .fullWidth()
  }
}
