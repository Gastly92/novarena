import Foundation
import os
import UIKit

/// One lazy load per bundled folder.
/// A bad package only disables that unit.
public struct ArtCatalog: Sendable {
  /// Unit folders shipped with the game.
  public static let shared = Self(
    Bundle.module.bundleURL.appending(
      path: "Assets"
    )
  )

  private typealias Load =
    Result<UnitPack, Error>

  private struct Entry: Sendable {
    let folder: URL
    let cache = OSAllocatedUnfairLock(
      initialState: Load?.none
    )

    func load() -> UnitPack? {
      cache.withLock { cached in
        if let cached {
          return try? cached.get()
        }
        let result = Load {
          try UnitPack(folder)
        }
        cached = result
        return try? result.get()
      }
    }
  }

  let painters = Painters()
  private let entries: [String: Entry]

  init(_ root: URL) {
    let files = try? FileManager.default
      .contentsOfDirectory(
        at: root,
        includingPropertiesForKeys: nil,
        options: .skipsHiddenFiles
      )
    var found = [String: Entry]()
    for url in files ?? [] {
      let key = url.lastPathComponent
      found[key] = Entry(folder: url)
    }
    entries = found
  }

  var keys: Set<String> {
    Set(entries.keys)
  }

  func pack(_ key: String?) -> UnitPack? {
    guard let key else {
      return nil
    }
    return entries[key]?.load()
  }

  func clip(
    _ key: String?, skill: String?
  ) -> Rig.Clip? {
    guard let skill else {
      return nil
    }
    let move = pack(key)?.info.skills[skill]
    return move?.clip
  }
}

@MainActor
extension ArtCatalog {
  private static var sheets =
    [String: UIImage]()

  /// The bust and full pose, side by side.
  /// Missing sheets keep the turn labels.
  public static func portrait(
    _ key: String?
  ) -> UIImage? {
    guard let key else {
      return nil
    }
    if let sheet = sheets[key] {
      return sheet
    }
    guard let pack = shared.pack(key)
    else { return nil }
    let file = pack.folder.appending(
      path: "portrait.png"
    )
    guard let image = UIImage(
      contentsOfFile: file.path
    ) else { return nil }
    let size = image.size
    guard size.width == size.height * 2
    else { return nil }
    sheets[key] = image
    return image
  }
}
