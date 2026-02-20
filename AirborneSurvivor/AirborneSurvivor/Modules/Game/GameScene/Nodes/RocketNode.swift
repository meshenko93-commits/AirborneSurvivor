//  Created for AirborneSurvivor in 2025
//  RocketNode.swift
//

import SpriteKit

// MARK: - RocketNode
final class RocketNode: SKSpriteNode {
    private let multiplier: CGFloat
    
    // MARK: - Tuning
    private let baseSpeed: CGFloat = 320
    private let turnRate: CGFloat = .pi / 1.1
    private let inputDeadzone: CGFloat = 0.0001
    private let aimLag: TimeInterval = 0.25
        
    // MARK: - Lag aiming
    private var timeAccum: TimeInterval = 0
    private var targetHistory: [(t: TimeInterval, p: CGPoint)] = []
    
    // MARK: - State
    private var velocity: CGVector = .zero

    private var trailManager: TrailManager?
    
    private var maxSpeed: CGFloat { baseSpeed * CGFloat(multiplier) }
    
    // MARK: - Init
    init(textureName: String = "img_rocket", multiplier: CGFloat) {
        self.multiplier = multiplier
        
        let tex = SKTexture(imageNamed: textureName)
        super.init(texture: tex, color: .clear, size: tex.size())
        zPosition = 4
        zRotation = 0
        configurePhysics(with: tex)
        seedForwardVelocity()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    // MARK: - Public API
    func update(toward targetPoint: CGPoint, dt: CGFloat) {
        let safeDt = min(max(0, dt), 1.0 / 60.0)
        timeAccum += TimeInterval(safeDt)
        appendTargetSample(point: targetPoint, time: timeAccum)
        
        let delayedPoint = sampleTarget(at: timeAccum - aimLag) ?? targetPoint
        rotateToward(point: delayedPoint, dt: safeDt)
        applyForwardVelocity()
        move(dt: safeDt)
    }
    
    func startTrail() {
        guard let scene = parent as? SKScene else { return }
        let trail = TrailManager(
            scene: scene,
            target: self,
            color: .customYellow,
            interval: 0.01,
            lifetime: 0.1
        )
        trail.start()
        self.trailManager = trail
    }
    
    func destroyRocket(_ atlas: SKTextureAtlas) {
        trailManager?.stop()
        trailManager = nil
        
        destroyAnimation(atlas)
    }
        
    // MARK: - Lag buffer helpers
    private func appendTargetSample(point: CGPoint, time: TimeInterval) {
        targetHistory.append((time, point))
        
        let keepFrom = time - 2.0
        
        while targetHistory.count > 2, targetHistory.first!.t < keepFrom {
            targetHistory.removeFirst()
        }
    }
    
    /// Возвращает позицию цели на запрошенном времени `tQuery` (линейная интерполяция между сэмплами).
    private func sampleTarget(at tQuery: TimeInterval) -> CGPoint? {
        guard let first = targetHistory.first, let last = targetHistory.last else { return nil }
        if tQuery <= first.t { return first.p }
        if tQuery >= last.t  { return last.p }
        
        for i in 0..<(targetHistory.count - 1) {
            let a = targetHistory[i]
            let b = targetHistory[i + 1]
            if a.t <= tQuery && tQuery <= b.t {
                let denom = max(b.t - a.t, 1e-6)
                let alpha = CGFloat((tQuery - a.t) / denom)
                return CGPoint(x: a.p.x + (b.p.x - a.p.x) * alpha,
                               y: a.p.y + (b.p.y - a.p.y) * alpha)
            }
        }
        return nil
    }
    
    private func rotateToward(point: CGPoint, dt: CGFloat) {
        let toTarget = CGVector(dx: point.x - position.x, dy: point.y - position.y)
        let len = hypot(toTarget.dx, toTarget.dy)
        guard len > inputDeadzone else { return }
        
        let heading = atan2(toTarget.dy, toTarget.dx)
        let targetZ = heading - .pi / 2
        let delta = zRotation.shortestAngle(to: targetZ)
        let maxStep = turnRate * dt
        zRotation += clamp(delta, -maxStep, maxStep)
    }
    
    private func applyForwardVelocity() {
        let fwd = forwardUnitVector
        velocity.dx = fwd.dx * maxSpeed
        velocity.dy = fwd.dy * maxSpeed
    }
    
    private var forwardUnitVector: CGVector {
        let angle = zRotation + .pi / 2
        return CGVector(dx: cos(angle), dy: sin(angle))
    }
    
    private func move(dt: CGFloat) {
        position.x += velocity.dx * dt
        position.y += velocity.dy * dt
    }
        
    private func configurePhysics(with tex: SKTexture) {
        let size = CGSize(width: tex.size().width * 1.3, height: tex.size().height)
        let center: CGPoint = .init(x: 0, y: size.height * 0.2)
        physicsBody = SKPhysicsBody(rectangleOf: size, center: center)
        physicsBody?.affectedByGravity = false
        physicsBody?.allowsRotation = false
        physicsBody?.linearDamping = 0
        physicsBody?.angularDamping = 0
        physicsBody?.categoryBitMask = PC.rocket
        physicsBody?.contactTestBitMask = PC.plane | PC.rocket | PC.drone
        physicsBody?.collisionBitMask = 0
    }
    
    private func seedForwardVelocity() {
        let fwd = forwardUnitVector
        velocity = CGVector(dx: fwd.dx * maxSpeed, dy: fwd.dy * maxSpeed)
    }
    
    private func destroyAnimation(_ atlas: SKTextureAtlas) {
        let textures = atlas.textureNames.sorted().map { atlas.textureNamed($0) }
        guard !textures.isEmpty else { return }
        physicsBody = nil
        removeAllChildren()
        removeAllActions()
        
        let setNewSize = SKAction.run {
            self.size = .init(width: 50, height: 50)
        }
        let anim = SKAction.animate(with: textures, timePerFrame: 0.08, resize: false, restore: false)
        let remove = SKAction.removeFromParent()
        let sequence = SKAction.sequence([setNewSize, anim, remove])
        run(sequence)
    }
}

import SwiftUI
struct GameView9445599_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
