//  Created for AirborneSurvivor in 2025
//  PlaneNode.swift
//

import SpriteKit

// MARK: - PlaneNode
final class PlaneNode: SKSpriteNode {
    // MARK: - Dependencies
    private let type: PlaneType
    private var trailManager: TrailManager?
    
    // MARK: - Shield
    private var shieldHits: Int = 0
    private var shieldNode: SKSpriteNode?
    
    // MARK: - Nitro
    private let nitroDevisor: CGFloat = 2
    private var nitroNode: SKSpriteNode?
        
    // MARK: - Tuning
    private let baseSpeed: CGFloat = 200
    private let inputDeadzone: CGFloat = 0.08
    
    // MARK: - State
    private(set) var velocity: CGVector = .zero
    private(set) var isFlying: Bool = true
    private var isInvincible: Bool = false
    
    private var maxSpeed: CGFloat {
        let baseSpeed = baseSpeed * (nitroNode != nil ? nitroDevisor : 1)
        return baseSpeed * CGFloat(type.speedMultiplier)
    }
    var speedMultiplier: CGFloat { CGFloat(type.speedMultiplier) }
    
    // MARK: - Init
    init(type: PlaneType) {
        self.type = type
        
        let tex = SKTexture(imageNamed: type.planeImage)
        super.init(texture: tex, color: .clear, size: tex.size())
        zPosition = 3
        zRotation = 0
        
        configurePhysics(with: tex)
        alignFacingUpAndSeedVelocity()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

extension PlaneNode {
    // MARK: - Update
    /// Обновление по направлению стика (dx, dy ∈ [-1…1]).
    func update(with input: CGVector, dt: CGFloat) {
        guard isFlying else { return }
        rotateTowardInputIfNeeded(input, dt: dt)
        updateForwardVelocity()
        advance(by: dt)
    }
    
    // MARK: - Trail
    /// Запуск трейла (используется существующий TrailManager API).
    func startTrail() {
        guard let scene = parent as? SKScene else { return }
        let trail = TrailManager(scene: scene, target: self, color: .white)
        trail.start()
        self.trailManager = trail
    }
    
    func destroy(_ atlas: SKTextureAtlas) {
        isFlying = false
        
        trailManager?.stop()
        trailManager = nil
        
        deactivateNitro(animated: false)
        destroyAnimation(atlas)
    }
    
    func startRecovery() {
        enableInvincibility(for: 2.0)
        startBlinking(for: 2.0)
    }
}

extension PlaneNode {
    // MARK: - Private helpers: movement
    private func rotateTowardInputIfNeeded(_ input: CGVector, dt: CGFloat) {
        let len = hypot(input.dx, input.dy)
        guard len > inputDeadzone else { return }

        let headingAngle = atan2(input.dy, input.dx)
        let targetZ = headingAngle - .pi / 2
        let delta = zRotation.shortestAngle(to: targetZ)

        let maxStep = type.turnRate * dt
        let step = delta.clamped(to: -maxStep...maxStep)
        zRotation += step
    }

    private func updateForwardVelocity() {
        let fwd = forwardUnitVector
        velocity.dx = fwd.dx * maxSpeed
        velocity.dy = fwd.dy * maxSpeed
    }

    private func advance(by dt: CGFloat) {
        position.x += velocity.dx * dt
        position.y += velocity.dy * dt
    }

    private var forwardUnitVector: CGVector {
        let angle = zRotation + .pi / 2
        return CGVector(dx: cos(angle), dy: sin(angle))
    }

    // MARK: - Private helpers: setup
    private func configurePhysics(with tex: SKTexture) {
        let size = CGSize(width: 10, height: tex.size().height * 0.5)
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.affectedByGravity = false
        physicsBody?.allowsRotation = false
        physicsBody?.linearDamping = 0
        physicsBody?.angularDamping = 0
        physicsBody?.categoryBitMask = PC.plane
        physicsBody?.contactTestBitMask = PC.rocket
        physicsBody?.collisionBitMask = 0
    }

    private func alignFacingUpAndSeedVelocity() {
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
            self.size = .init(width: 150, height: 150)
        }
        let anim = SKAction.animate(with: textures, timePerFrame: 0.08, resize: false, restore: false)
        let remove = SKAction.removeFromParent()
        let sequence = SKAction.sequence([setNewSize, anim, remove])
        run(sequence)
    }
}

extension PlaneNode {
    private func enableInvincibility(for duration: TimeInterval = 2.0) {
        isInvincible = true
        
        run(.sequence([
            .wait(forDuration: duration),
            .run { [weak self] in self?.isInvincible = false }
        ]))
    }
    
    private func startBlinking(for duration: TimeInterval) {
        removeAction(forKey: "planeBlink")
        
        let blink = SKAction.sequence([
            .fadeAlpha(to: 0.2, duration: 0.1),
            .fadeAlpha(to: 1.0, duration: 0.1)
        ])
        let repeatCount = Int(duration / 0.2)
        let sequence = SKAction.sequence([
            .repeat(blink, count: repeatCount),
            .run { [weak self] in self?.alpha = 1.0 }
        ])
        run(sequence, withKey: "planeBlink")
    }
}

//MARK: - Shield methods
extension PlaneNode {
    func activateShield(
        hits: Int = 3,
        texture: SKTexture? = SKTexture(imageNamed: "img_shield")
    ) {
        shieldHits = max(hits, 0)
        addShieldVisual(texture: texture)
        updateShieldVisualForHits()
    }

    /// Поглощает одно попадание щитом. Если щита не осталось — вызывает onDepleted.
    func consumeShieldHit(onDepleted: () -> Void) {
        shieldHits -= 1

        if shieldHits > 0 {
            hitPulseShield()
            updateShieldVisualForHits()
        } else {
            deactivateShield()
            onDepleted()
        }
    }

    private func deactivateShield() {
        shieldHits = 0
        removeShieldVisual()
    }
}

extension PlaneNode {
    private func addShieldVisual(texture: SKTexture?) {
        if shieldNode == nil {
            let node = SKSpriteNode(texture: texture)
            node.zPosition = 1
            node.blendMode = .add
            node.name = "shield"
            shieldNode = node
            addChild(node)
        } else {
            shieldNode?.texture = texture
            shieldNode?.isHidden = false
        }
        layoutShield()
        spawnShieldAppearFX()
    }

    private func layoutShield() {
        guard let shield = shieldNode else { return }
        let scaleMargin: CGFloat = 1.25
        shield.size = CGSize(width: size.width * scaleMargin, height: size.height * scaleMargin)
        shield.position = .zero
    }

    private func removeShieldVisual(animated: Bool = true) {
        guard let shield = shieldNode else { return }
        shieldNode = nil
        shield.removeAllActions()

        guard animated else {
            shield.removeFromParent()
            return
        }
        let burstUp = SKAction.group([
            .scale(to: 1.18, duration: 0.08),
            .fadeAlpha(to: min(shield.alpha + 0.1, 1.0), duration: 0.08)
        ])
        let fadeOut = SKAction.group([
            .scale(to: 0.85, duration: 0.14),
            .fadeOut(withDuration: 0.14)
        ])
        let ringFX = SKAction.run { [weak self, weak shield] in
            guard let self = self, let parent = shield?.parent else { return }
            self.spawnShieldBreakRing(on: parent)
        }
        shield.run(.sequence([burstUp, ringFX, fadeOut, .removeFromParent()]))
    }
    
    private func spawnShieldBreakRing(on parent: SKNode) {
        let r0 = max(size.width, size.height) * 0.6
        let ring = SKShapeNode(circleOfRadius: r0)
        ring.position = .zero
        ring.strokeColor = .white
        ring.fillColor = .clear
        ring.lineWidth = 2
        ring.alpha = 0.8
        ring.zPosition = 2
        ring.blendMode = .add
        addChild(ring)
        
        let grow = SKAction.scale(to: 1.35, duration: 0.18)
        let fade = SKAction.fadeOut(withDuration: 0.18)
        ring.run(.sequence([.group([grow, fade]), .removeFromParent()]))
    }

    private func updateShieldVisualForHits() {
        let baseAlpha: CGFloat = 0.6
        let step: CGFloat = 0.15
        let clamped = max(min(shieldHits, 3), 0)
        let targetAlpha = baseAlpha + step * CGFloat(clamped)
        shieldNode?.run(.fadeAlpha(to: targetAlpha, duration: 0.08))
    }

    private func hitPulseShield() {
        guard let shield = shieldNode else { return }
        let pulseUp = SKAction.group([
            .scale(to: 1.08, duration: 0.06),
            .fadeAlpha(to: min(shield.alpha + 0.15, 1.0), duration: 0.06)
        ])
        let pulseDown = SKAction.group([
            .scale(to: 1.0, duration: 0.12),
            .fadeAlpha(to: max(shield.alpha - 0.15, 0.0), duration: 0.12)
        ])
        shield.run(.sequence([pulseUp, pulseDown]))
    }

    private func spawnShieldAppearFX() {
        guard let shield = shieldNode else { return }
        shield.setScale(0.85)
        shield.alpha = 0.0
        let appear = SKAction.group([
            .scale(to: 1.0, duration: 0.12),
            .fadeAlpha(to: 0.9, duration: 0.12)
        ])
        shield.run(appear)
    }
}

// MARK: - Nitro FX
extension PlaneNode {
    /// Включает нитро на заданную длительность (по умолчанию 5 сек).
    /// Использует одиночную текстуру огня `img_nitro`.
    func activateNitro(
        duration: TimeInterval = 5.0,
        texture: SKTexture = SKTexture(imageNamed: "img_line_nitro"),
        onDepleted: @escaping () -> Void
    ) {
        addNitroVisual(texture: texture)
        layoutNitro()
        startNitroLoop()
        
        let timer = SKAction.sequence([
            .wait(forDuration: duration),
            .run { [weak self] in self?.deactivateNitro(animated: true) }
        ])
        run(timer) { onDepleted() }
    }
}

extension PlaneNode {
    /// Выключает нитро (по умолчанию с коротким растворением).
    private func deactivateNitro(animated: Bool = true) {
        removeAction(forKey: "nitroTimer")
        guard let flame = nitroNode else { return }
        flame.removeAction(forKey: "nitroLoop")

        if animated {
            let fade = SKAction.group([
                .fadeOut(withDuration: 0.15),
                .scaleY(to: 0.7, duration: 0.15)
            ])
            flame.run(.sequence([fade, .removeFromParent()]))
        } else {
            flame.removeFromParent()
        }
        nitroNode = nil
    }
    
    private func addNitroVisual(texture: SKTexture) {
        if nitroNode == nil {
            let flame = SKSpriteNode(texture: texture)
            flame.name = "nitro"
            flame.blendMode = .add
            flame.alpha = 0.0
            flame.zPosition = -1
            nitroNode = flame
            addChild(flame)
        } else {
            nitroNode?.texture = texture
            nitroNode?.isHidden = false
        }
        nitroNode?.setScale(1.0)
        nitroNode?.run(.fadeAlpha(to: 0.95, duration: 0.12))
    }

    private func layoutNitro() {
        guard let flame = nitroNode else { return }

        let width  = size.width * 0.25
        let height = (size.height * 2) / nitroDevisor
        flame.size = CGSize(width: width, height: height)

        let tailOffsetY = -size.height / 2.2 - height / 2
        flame.position = CGPoint(x: 0, y: tailOffsetY)
        flame.zRotation = 0
    }

    /// Живая анимация пламени (пульс + лёгкий шум по альфе).
    private func startNitroLoop() {
        guard let flame = nitroNode else { return }

        let up = SKAction.group([
            .scaleY(to: 1.12, duration: 0.08),
            .fadeAlpha(to: 1.0, duration: 0.08)
        ])
        let down = SKAction.group([
            .scaleY(to: 0.96, duration: 0.12),
            .fadeAlpha(to: 0.9, duration: 0.12)
        ])
        let jitter = SKAction.sequence([up, down])
        flame.run(.repeatForever(jitter), withKey: "nitroLoop")
    }
}

import SwiftUI
struct GameView999_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
