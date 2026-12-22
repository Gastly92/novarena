import Foundation

extension Rig {
  /// Eight joint matrices and a drive
  /// distance per frame, at 60 Hz.
  struct ExtraMotion {
    static let width = Rig.joints + 1
    let values: [Float]

    init(_ data: Data) throws {
      let count = Rig.frames * Self.width
      guard data.count == count * 4 else {
        throw Problem.invalid
      }
      values = data.withUnsafeBytes { raw in
        (0..<count).map {
          raw.loadUnaligned(
            fromByteOffset: $0 * 4,
            as: Float.self
          )
        }
      }
      guard values.allSatisfy(\.isFinite)
      else { throw Problem.invalid }
    }
  }

  func drive(
    _ frame: Int, _ clip: Clip
  ) -> Float {
    if let extra = extras[clip] {
      let end = (frame + 1)
        * ExtraMotion.width
      return extra.values[end - 1]
    }
    return value(frame, 0)
  }
}

extension Rig.Clip {
  var strikes: Bool {
    self == .swing || self == .thrust
      || self == .hilt
  }

  var speed: Double {
    switch self {
    case .hilt:
      2.5
    case .thrust:
      1.25
    default:
      1
    }
  }
}
