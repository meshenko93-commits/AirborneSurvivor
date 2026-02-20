//  Created for AirborneSurvivor in 2025
//  RocketsManager.swift
//

import SpriteKit

// MARK: - RocketsManager
final class RocketsManager {
    // MARK: - Weak refs
    private weak var scene: SKScene?
    private weak var targetPlane: PlaneNode?
    
    private let viewportSize: CGSize

    // MARK: - Config
    private let spawnIntervalRange: ClosedRange<TimeInterval> = 2...6
    private let maxConcurrent: Int = 5
    private let minSpawnDistanceToPlane: CGFloat = 580
    private let rocketTextureName: String = "img_rocket"
    private let spawnMargin: CGFloat = 40
    private let spawnRingWidth: CGFloat = 120
    private let initialDelayValue: TimeInterval = 2.0
    
    // MARK: - State
    private var rockets: [RocketNode] = []
    private var running = false
    private var actionKey: String { "rockets.spawn.loop.\(ObjectIdentifier(self))" }

    // MARK: - Init
    init(scene: SKScene,
         targetPlane: PlaneNode,
         viewportSize: CGSize) {
        self.scene = scene
        self.targetPlane = targetPlane
        self.viewportSize = viewportSize
    }

    // MARK: - Control
    func start() {
        guard !running, let scene else { return }
        running = true

        let initialDelay = SKAction.wait(forDuration: initialDelayValue)

        let tick = SKAction.run { [weak self] in self?.maybeSpawn() }
        let interval = TimeInterval.random(in: spawnIntervalRange)
        let wait = SKAction.wait(forDuration: interval)
        let loop = SKAction.repeatForever(.sequence([tick, wait]))

        let startSequence = SKAction.sequence([initialDelay, loop])

        scene.run(startSequence, withKey: actionKey)
    }

    func stop() {
        running = false
        scene?.removeAction(forKey: actionKey)
    }

    // MARK: - Game loop hook
    /// Вызывай из `scene.update(_:)`.
    func update(dt: CGFloat) {
        guard let plane = targetPlane else { return }

        for rocket in rockets {
            let targetPos = plane.position
            rocket.update(toward: targetPos, dt: dt)
        }
    }

    func destroy(_ rocket: RocketNode, _ atlas: SKTextureAtlas) {
        if let index = rockets.firstIndex(where: { $0 === rocket }) {
            rocket.destroyRocket(atlas)
            rockets.remove(at: index)
        }
    }
    
    func destroyAll(_ atlas: SKTextureAtlas) {
        rockets.forEach { $0.destroyRocket(atlas) }
        rockets.removeAll()
    }
    
    // MARK: - Spawning
    private func maybeSpawn() {
        guard let plane = targetPlane else { return }
        guard rockets.count < maxConcurrent else { return }

        let screenRect = currentViewportRect(centerAt: plane.position)

        var point: CGPoint = .zero
        var tries = 8
        repeat {
            point = randomPointOutside(rect: screenRect,
                                       margin: spawnMargin,
                                       ringWidth: spawnRingWidth)
            tries -= 1
        } while tries > 0 && point.distance(to: plane.position) < minSpawnDistanceToPlane

        spawnRocket(at: point)
    }

    private func spawnRocket(at p: CGPoint) {
        guard let scene, let multiplier = targetPlane?.speedMultiplier else { return }
        let rocket = RocketNode(textureName: rocketTextureName, multiplier: multiplier)
        rocket.position = p
        rocket.zPosition = 2
        scene.addChild(rocket)
        rockets.append(rocket)
        rocket.startTrail()
    }

    // MARK: - Viewport helpers
    private func currentViewportRect(centerAt center: CGPoint) -> CGRect {
        CGRect(x: center.x - viewportSize.width  * 0.5,
               y: center.y - viewportSize.height * 0.5,
               width: viewportSize.width,
               height: viewportSize.height)
    }

    /// Случайная точка вне `rect`: одна из 4 сторон + выталкивание наружу.
    private func randomPointOutside(rect: CGRect, margin: CGFloat, ringWidth: CGFloat) -> CGPoint {
        let side = [Side.left, Side.right].randomElement()!
        let push = CGFloat.random(in: margin...(margin + max(ringWidth, 0)))
        
        switch side {
            case .left:
                return CGPoint(x: rect.minX - push, y: CGFloat.random(in: rect.minY...rect.maxY))
            case .right:
                return CGPoint(x: rect.maxX + push, y: CGFloat.random(in: rect.minY...rect.maxY))
            default:
                return .zero
        }
    }
}

enum Side: CaseIterable { case top, bottom, left, right }

import SwiftUI
struct GameView3124999_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
