import SwiftUI

extension View {
  /// Fades in and out, over and over, to
  /// show what a planned strike would do
  /// (from 0.0.48's feedback); held still,
  /// lit, with `stillBlink` on.
  func blinks() -> some View {
    modifier(Blink())
  }
}

/// What `blinks()` does.
private struct Blink: ViewModifier {
  @Environment(\.stillBlink)
  private var still
  @State private var dim = false

  func body(content: Content) -> some View {
    content
      .opacity(dim ? 0.3 : 1)
      .onAppear {
        withAnimation(.blink(still: still)) {
          dim = !still
        }
      }
  }
}
