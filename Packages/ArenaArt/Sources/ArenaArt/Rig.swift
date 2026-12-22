import Foundation
import simd

struct Rig {
  enum Clip: Int {
    case idle, trot, swing, recoil
    case thrust, hilt, down
  }

  enum Problem: Error {
    case invalid, graphics
  }

  static let frames = 132
  static let rate = 60
  static let stride = 516
  static let joints = 128
  let weapon: UnitPack.Weapon?
  let extras: [Clip: ExtraMotion]
  let poses: [Float]

  init(
    _ folder: URL, _ blade: UnitPack.Weapon?
  ) throws {
    weapon = blade
    func read(
      _ name: String
    ) throws -> Data {
      try Data(
        contentsOf: folder.appending(
          path: name + ".bin"
        )
      )
    }
    extras = try [
      .thrust: ExtraMotion(read("thrust")),
      .hilt: ExtraMotion(read("hilt")),
      .down: ExtraMotion(read("down")),
    ]
    let data = try read("motion")
    let size = Self.frames * Self.stride
    guard data.count == 16 + 4 * size else {
      throw Problem.invalid
    }
    let header =
      data.withUnsafeBytes { raw in
        (0..<4).map {
          Int(raw.loadUnaligned(
            fromByteOffset: $0 * 4,
            as: UInt32.self
          ))
        }
      }
    guard header == [
      1, Self.rate, Self.frames, Self.stride,
    ] else { throw Problem.invalid }
    poses = data.withUnsafeBytes { raw in
      (0..<size).map {
        raw.loadUnaligned(
          fromByteOffset: 16 + $0 * 4,
          as: Float.self
        )
      }
    }
    guard poses.allSatisfy(\.isFinite)
    else { throw Problem.invalid }
  }

  func sample(
    _ frame: Int,
    _ clip: Clip
  ) -> ArraySlice<Float> {
    if let extra = extras[clip] {
      let offset = frame * ExtraMotion.width
      let end = offset + Self.joints
      return extra.values[offset..<end]
    }
    let base = frame * Self.stride
      + clip.rawValue * Self.joints
    return poses[base..<base + Self.joints]
  }

  func value(
    _ frame: Int,
    _ field: Int
  ) -> Float {
    poses[frame * Self.stride + 512 + field]
  }
}
