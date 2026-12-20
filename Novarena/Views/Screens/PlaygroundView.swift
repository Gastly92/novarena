import ArenaArt
import SwiftUI

struct PlaygroundView: View {
  @Environment(\.stillArena)
  private var still
  @State private var play = Playback()
  @State private var cursor = FrameCursor()

  var body: some View {
    ScrollView {
      VStack(spacing: 16) {
        Text("Gerald")
          .font(.title.bold())
        motionPicker
        ArtStage(
          play,
          cursor: cursor,
          still: still,
          failure: String(
            localized: "Art unavailable"
          )
        )
        .frame(height: 300)
        .background(.white.opacity(0.09))
        .clipShape(.rect(cornerRadius: 16))
        controls
      }
      .padding()
    }
    .background(Look.ground)
    .navigationTitle("Animation playground")
    .navigationBarTitleDisplayMode(.inline)
  }

  private var motionPicker: some View {
    Picker(
      "Motion", selection: $play.mode
    ) {
      Text("Holy Blade").tag(0)
      Text("Idle").tag(1)
      Text("Trot").tag(2)
      Text("Crowd").tag(3)
      Text(verbatim: "Judgement Thrust")
        .tag(4)
      Text(verbatim: "Hilt of Dawn")
        .tag(5)
      Text(verbatim: "Holy Blade • KO")
        .tag(6)
    }
    .pickerStyle(.menu)
    .testID("playground-motion")
  }

  private var controls: some View {
    VStack(spacing: 12) {
      Toggle("Pause", isOn: $play.paused)
        .onChange(of: play.paused) {
          play.frame = cursor.frame
        }
      Toggle(
        "Red attacks", isOn: $play.reversed
      )
      .disabled(
        play.mode == 1 || play.mode == 2
      )
      Text("Frame")
      Slider(
        value: $play.frame,
        in: 0...play.last,
        step: 1
      ) { Text("Frame") }
      .disabled(!play.paused)
      Text("Facing \(Int(play.angle))°")
      Slider(
        value: $play.angle, in: 0...360
      ) { Text("Facing") }
      Text("Zoom")
      Slider(
        value: $play.zoom, in: 0.5...2.5
      ) { Text("Zoom") }
      Button("Reset") {
        play.reset(cursor)
      }
      .buttonStyle(.game)
    }
    .onChange(of: play.mode) {
      play.frame = 0
    }
  }
}
