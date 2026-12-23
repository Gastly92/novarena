import QuartzCore
import SpriteKit
import UIKit

/// A number over a unit as it's hit or
/// mended (0.0.80's notes: damage shown
/// big over the unit).
struct Pop: Equatable {
  let unit: Int
  /// What it gained: below zero, damage.
  let amount: Int
  let began: Double
  let pace: Double

  var end: Double {
    began + 0.9 / pace
  }

  /// How a number looks at a moment: how
  /// solid, how far it has risen and how
  /// big.
  struct Look {
    let alpha: Double
    let rise: Double
    let size: Double
  }

  /// How it looks at `now`; none before
  /// it begins or once it's gone.
  func look(at now: Double) -> Look? {
    let part = (now - began) * pace / 0.9
    guard part >= 0, part < 1 else {
      return nil
    }
    let left = 1 - part
    return Look(
      alpha: min(1, left / 0.3),
      rise: 28 * (1 - left * left),
      size: 1 + 0.4 * max(0, 1 - part * 6)
    )
  }

  /// Its label's node name.
  static let name = "pop"

  /// "1,004" for damage, "+700" mended.
  var text: String {
    let size = abs(amount).formatted()
    return amount < 0 ? size : "+\(size)"
  }
}

public extension BattleMotion {
  /// Show `amount` over unit `id`: as
  /// the hit queued for it lands, else
  /// as what was last queued takes
  /// effect (`cue`: after the walk to
  /// it, once the view is there), a
  /// moment after an earlier number.
  mutating func pop(
    _ amount: Int, over id: Int
  ) {
    let now = CACurrentMediaTime()
    pops.removeAll { $0.end <= now }
    let hit = tracks[id]?.last {
      $0.clip == .recoil || $0.clip == .down
    }
    let lands = hit.map {
      $0.began + Double(31 - $0.firstFrame)
        / Double(Rig.rate) / $0.pace
    }
    let before = pops.last { $0.unit == id }
    let earlier = before.map {
      $0.began + 0.3 / pace
    }
    let times = [lands, earlier]
      .compactMap(\.self)
    pops.append(Pop(
      unit: id,
      amount: amount,
      began: times.reduce(
        max(now, cue), max
      ),
      pace: pace
    ))
  }
}

@MainActor
extension Pop {
  /// A label that rises from `spot` and
  /// fades, on this pop's clock.
  func node(at spot: CGPoint) -> SKNode {
    let label = SKLabelNode()
    let face = UIFont.systemFont(
      ofSize: 30, weight: .black
    )
    label.attributedText =
      NSAttributedString(
        string: text,
        attributes: [
          .font: face,
          .foregroundColor: amount < 0
            ? UIColor.white
            : UIColor.systemGreen,
          .strokeColor: UIColor.black,
          .strokeWidth: -4,
        ]
      )
    label.name = Self.name
    label.zPosition = 20_000
    let rise = Rise(
      pop: self, label: label, from: spot
    )
    rise.draw()
    let tick = SKAction.customAction(
      withDuration: 60
    ) { _, _ in
      Task { @MainActor in
        rise.draw()
      }
    }
    label.run(.repeatForever(tick))
    return label
  }
}

@MainActor
struct Rise {
  let pop: Pop
  weak var label: SKLabelNode?
  let from: CGPoint

  func draw() {
    guard let label else {
      return
    }
    let now = CACurrentMediaTime()
    guard let look = pop.look(at: now)
    else {
      label.alpha = 0
      if now >= pop.end {
        label.removeAllActions()
      }
      return
    }
    label.alpha = look.alpha
    label.setScale(look.size)
    label.position = CGPoint(
      x: from.x, y: from.y + look.rise
    )
  }
}
