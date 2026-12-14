import MetalKit
import SpriteKit
import SwiftUI

/// SpriteKit floor with a transparent
/// Metal surface for all actors.
public struct ArtStage: UIViewRepresentable {
  let playback: Playback
  let cursor: FrameCursor
  let still: Bool
  let failure: String

  public init(
    _ playback: Playback,
    cursor: FrameCursor,
    still: Bool,
    failure: String
  ) {
    self.cursor = cursor
    self.playback = playback
    self.still = still
    self.failure = failure
  }

  public func makeUIView(
    context _: Context
  ) -> UIView {
    if still {
      return UIView()
    }
    guard let device =
      MTLCreateSystemDefaultDevice(),
      let painter = try? Painter(device)
    else {
      let label = UILabel()
      label.text = failure
      label.numberOfLines = 0
      label.textAlignment = .center
      return label
    }
    return CanvasStage(
      device, painter, cursor
    )
  }

  public func updateUIView(
    _ view: UIView, context _: Context
  ) {
    (view as? CanvasStage)?.apply(playback)
  }
}

@MainActor
private final class CanvasStage: UIView,
  MTKViewDelegate {
  private let cursor: FrameCursor
  private let painter: Painter
  private let floorScene = SKScene()
  private var rings = [SKShapeNode]()
  private var settings = Playback()
  private var last = 0.0
  private var clock = 0.0
  private let surface: MTKView

  init(
    _ device: any MTLDevice,
    _ painter: Painter,
    _ cursor: FrameCursor
  ) {
    self.cursor = cursor
    self.painter = painter
    surface = MTKView(
      frame: .zero, device: device
    )
    super.init(frame: .zero)
    let floorView = SKView()
    floorView.isAsynchronous = false
    floorScene.scaleMode = .resizeFill
    floorScene.backgroundColor = .clear
    floorView.allowsTransparency = true
    floorView.backgroundColor = .clear
    floorView.presentScene(floorScene)
    attach(floorView)
    surface.isOpaque = false
    surface.backgroundColor = .clear
    surface.clearColor = MTLClearColorMake(
      0, 0, 0, 0
    )
    surface.depthStencilPixelFormat =
      .depth32Float
    surface.delegate = self
    attach(surface)
    for index in 0..<12 {
      let ring = SKShapeNode(
        ellipseOf: CGSize(
          width: 50, height: 25
        )
      )
      ring.strokeColor =
        index.isMultiple(of: 2)
        ? .systemBlue : .systemRed
      ring.fillColor = ring.strokeColor
        .withAlphaComponent(0.24)
      ring.lineWidth = 1.5
      floorScene.addChild(ring)
      rings.append(ring)
    }
  }

  required init?(coder _: NSCoder) {
    nil
  }

  private func attach(_ view: UIView) {
    view.frame = bounds
    view.autoresizingMask = [
      .flexibleWidth, .flexibleHeight,
    ]
    addSubview(view)
  }

  func apply(_ next: Playback) {
    if settings.mode != next.mode
      || settings.reversed != next.reversed {
      clock = 0
    }
    settings = next
    surface.isPaused = next.paused
    surface.enableSetNeedsDisplay =
      next.paused
    if next.paused {
      clock = min(next.frame, next.last)
      last = 0
      surface.setNeedsDisplay()
    }
  }

  func mtkView(
    _: MTKView,
    drawableSizeWillChange _: CGSize
  ) {
    last = 0
  }

  func draw(in view: MTKView) {
    let size = view.bounds.size
    guard size.width > 0, size.height > 0,
      window != nil else { return }
    let now = CACurrentMediaTime()
    if !settings.paused {
      if last > 0 {
        clock += min(0.1, now - last) * 60
      }
      last = now
    }
    let tick = Int(clock)
      % (Int(settings.last) + 1)
    cursor.frame = Double(tick)
    var actors = [Actor]()
    for (index, ring) in rings.enumerated() {
      ring.isHidden = index >= settings.count
      if !ring.isHidden {
        let actor = Actor(
          index,
          settings,
          painter.gerald,
          tick: tick,
          size: size
        )
        ring.position = actor.base
        ring.setScale(CGFloat(settings.zoom))
        actors.append(actor)
      }
    }
    painter.draw(view, actors: actors)
  }
}
