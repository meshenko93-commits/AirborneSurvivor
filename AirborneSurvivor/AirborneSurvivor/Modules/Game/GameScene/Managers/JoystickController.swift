//  Created for AirborneSurvivor in 2025
//  JoystickController.swift
//

import SpriteKit

//MARK: - JoystickController
final class JoystickController {
    private(set) var vector: CGVector = .zero
    private(set) var strength: CGFloat = 0
    
    private var baseRadius: CGFloat = 60
    private var knobRadius: CGFloat = 28
    private var deadzone: CGFloat = 6
    private var maxDistance: CGFloat { baseRadius }

    var isVisible: Bool = false {
        didSet { root.isHidden = !isVisible }
    }
    // Узлы
    private let root = SKNode()
    private let base = SKShapeNode(circleOfRadius: 60)
    private let knob = SKShapeNode(circleOfRadius: 28)

    // Служебное
    private weak var camera: SKCameraNode?
    private weak var scene: SKScene?
    private var trackingTouch: UITouch?
    private var startPoint: CGPoint = .zero

    // MARK: - Init / Attach
    init(scene: SKScene, camera: SKCameraNode) {
        self.scene = scene
        self.camera = camera

        base.lineWidth = 2
        base.strokeColor = .white.withAlphaComponent(0.8)
        base.fillColor = .white.withAlphaComponent(0.12)
        base.zPosition = 10_000

        knob.lineWidth = 0
        knob.fillColor = .white.withAlphaComponent(0.85)
        knob.zPosition = base.zPosition + 1

        root.zPosition = base.zPosition
        root.isHidden = true
        root.addChild(base)
        root.addChild(knob)

        camera.addChild(root)
    }

    // MARK: - Apply sizes
    func applySizes(baseRadius: CGFloat, knobRadius: CGFloat) {
        self.baseRadius = baseRadius
        self.knobRadius = knobRadius
        base.path = CGPath(ellipseIn: CGRect(x: -baseRadius, y: -baseRadius, width: baseRadius*2, height: baseRadius*2), transform: nil)
        knob.path = CGPath(ellipseIn: CGRect(x: -knobRadius, y: -knobRadius, width: knobRadius*2, height: knobRadius*2), transform: nil)
    }

    // MARK: - Touch handling
    func touchesBegan(_ touches: Set<UITouch>) {
        guard trackingTouch == nil, let scene = scene, let cam = camera else { return }
        guard let touch = touches.first else { return }
        
        let locInScene = touch.location(in: scene)
        let locInCamera = cam.convert(locInScene, from: scene)
        startPoint = locInCamera

        isVisible = true
        trackingTouch = touch
        vector = .zero
        strength = 0

        root.position = startPoint
        base.alpha = 0
        knob.alpha = 0
        knob.position = .zero
        base.run(.fadeAlpha(to: 1, duration: 0.08))
        knob.run(.fadeAlpha(to: 1, duration: 0.08))
    }

    func touchesMoved(_ touches: Set<UITouch>) {
        guard let tracking = trackingTouch, touches.contains(tracking),
              let cam = camera else { return }

        let point = tracking.location(in: cam)
        let delta = CGPoint(x: point.x - startPoint.x, y: point.y - startPoint.y)

        let dist = hypot(delta.x, delta.y)
        let clampedDist = min(dist, maxDistance)
        let dir = dist > 0 ? CGPoint(x: delta.x / dist, y: delta.y / dist) : .zero
        let clamped = CGPoint(x: dir.x * clampedDist, y: dir.y * clampedDist)

        let effective = (clampedDist <= deadzone) ? .zero : clamped

        knob.position = effective

        vector = CGVector(dx: effective.x / maxDistance, dy: effective.y / maxDistance)
        strength = min(1, clampedDist / maxDistance)
    }

    func touchesEnded(_ touches: Set<UITouch>) {
        guard let tracking = trackingTouch, touches.contains(tracking) else { return }
        trackingTouch = nil
        vector = .zero
        strength = 0

        let fade = SKAction.fadeOut(withDuration: 0.08)
        base.run(fade)
        knob.run(fade) { [weak self] in
            self?.isVisible = false
            self?.knob.position = .zero
        }
    }

    func cancel() {
        trackingTouch = nil
        vector = .zero
        strength = 0
        isVisible = false
        knob.position = .zero
        base.removeAllActions()
        knob.removeAllActions()
    }
}
