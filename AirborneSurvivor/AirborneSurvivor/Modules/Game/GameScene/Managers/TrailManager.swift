//  Created for AirborneSurvivor in 2025
//  EngineTrailManager.swift
//

import SpriteKit

// MARK: - EngineTrailManager
final class TrailManager {
    // Nodes
    private weak var scene: SKScene?
    private weak var target: SKNode?

    private let layer = SKNode()

    private let color: SKColor
    private let interval: TimeInterval
    private let lifetime: TimeInterval
    
    // Config
    private let radius: CGFloat = 4
    private let startAlpha: CGFloat = 0.9
    private let blendMode: SKBlendMode = .add
    private let zOffset: CGFloat = -1
    private let minSpacing: CGFloat = 0

    // Pull
    private let maxPoolSize = 20
    private var usePooling = true
    private var pool: [SKShapeNode] = []

    // State
    private var isRunning = false
    private var offsetLocal: CGPoint = .zero
    private var lastEmitPoint: CGPoint?
    private var actionKey: String { "trail.loop.\(ObjectIdentifier(self))" }
    
    init(scene: SKScene,
         target: SKNode,
         color: SKColor,
         interval: TimeInterval = 0.05,
         lifetime: TimeInterval = 0.5
    ) {
        self.scene = scene
        self.target = target
        self.color = color
        self.interval = interval
        self.lifetime = lifetime

        layer.name = "trail.layer.\(ObjectIdentifier(self))"
        layer.zPosition = (scene.zPosition) + zOffset
    }
    
    // MARK: - API
    func start() {
        guard let scene, let target else { return }
        lastEmitPoint = nil
        guard !isRunning else { return }
        isRunning = true

        if layer.parent == nil { scene.addChild(layer) }
        offsetLocal = CGPoint(x: 0, y: -target.frame.height / 2)

        runLoop()
    }

    func stop() {
        isRunning = false
        scene?.removeAction(forKey: actionKey)

        layer.removeAllActions()
        layer.removeAllChildren()
        layer.removeFromParent()

        pool.removeAll()

        lastEmitPoint = nil
    }

    func reset() { lastEmitPoint = nil }

    // MARK: - Loop
    private func runLoop() {
        guard let scene else { return }
        scene.removeAction(forKey: actionKey)

        let tick = SKAction.run { [weak self, weak scene] in
            guard let self, let scene else { return }
            self.emitIfNeeded(scene)
        }
        let wait = SKAction.wait(forDuration: interval)
        scene.run(.repeatForever(.sequence([tick, wait])), withKey: actionKey)
    }

    private func emitIfNeeded(_ scene: SKScene) {
        guard let target else { return }
        guard let emitPoint = target.convertOptional(offsetLocal, to: scene) else { return }

        if minSpacing > 0, let last = lastEmitPoint, last.distance(to: emitPoint) < minSpacing {
            return
        }
        lastEmitPoint = emitPoint
        spawnDot(at: emitPoint)
    }

    // MARK: - Spawn & Pool
    private func spawnDot(at point: CGPoint) {
        let dot = dequeueDot()
        dot.removeAllActions()
        dot.position = point
        dot.alpha = startAlpha
        dot.setScale(1.0)
        dot.zPosition = 3
        layer.addChild(dot)

        let fade = SKAction.fadeOut(withDuration: lifetime)
        let scale = SKAction.scale(to: 0.5, duration: lifetime)
        let recycle = SKAction.run { [weak self, weak dot] in
            guard let self, let dot else { return }
            dot.removeFromParent()
            self.recycle(dot)
        }
        dot.run(.sequence([.group([fade, scale]), recycle]))
    }

    private func dequeueDot() -> SKShapeNode {
        if usePooling, let n = pool.popLast() {
            n.isHidden = false
            n.fillColor = color
            n.strokeColor = color
            n.lineWidth = 0
            n.blendMode = blendMode
            return n
        }
        let n = SKShapeNode(circleOfRadius: radius)
        n.name = "trail.dot"
        n.fillColor = color
        n.strokeColor = color
        n.lineWidth = 0
        n.blendMode = blendMode
        return n
    }

    private func recycle(_ node: SKShapeNode) {
        guard usePooling, pool.count < maxPoolSize else { return }
        node.isHidden = true
        pool.append(node)
    }
}

private extension SKNode {
    func convertOptional(_ point: CGPoint, to node: SKNode) -> CGPoint? {
        guard scene != nil, node.scene != nil else { return nil }
        return convert(point, to: node)
    }
}


import SwiftUI
struct GameView1555555_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
