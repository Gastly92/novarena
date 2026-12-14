import Foundation
import simd

/// The checked-in Gerald pack. All
/// instances share the same immutable data.
struct Gerald {
  enum Clip: Int {
    case idle, trot, holyBlade, recoil
  }

  enum Problem: Error {
    case missing, invalid, graphics
  }

  static let frames = 132
  static let rate = 60
  static let stride = 516
  static let joints = 128
  static let meshSize = 1_696_144
  static let vertices = 60_350

  let poses: [Float]

  static func read(
    _ name: String
  ) throws -> Data {
    guard let url = Bundle.module.url(
      forResource: name,
      withExtension: nil,
      subdirectory: "Assets"
    ) else { throw Problem.missing }
    return try Data(contentsOf: url)
  }

  init() throws {
    let data = try Self.read("motion.bin")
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
  }

  func sample(
    _ frame: Int,
    _ clip: Clip
  ) -> ArraySlice<Float> {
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
