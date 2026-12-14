import SwiftUI

/// How the arena is shown, set for tests.
extension EnvironmentValues {
  /// For snapshots: a still placeholder in
  /// place of the SpriteKit arena, which
  /// snapshot tests can't draw.
  @Entry var stillArena = false
  /// For UI tests: the arena says what its
  /// middle shows (`ArenaScale.says`), so
  /// a test can tap a spot in centimetres.
  @Entry var arenaProbe = false
  /// For snapshots and UI tests: what
  /// blinks holds still, lit, so
  /// screens match and tests see the app
  /// idle.
  @Entry var stillBlink = false
}
