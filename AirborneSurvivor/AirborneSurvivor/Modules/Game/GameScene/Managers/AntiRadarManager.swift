//  Created for AirborneSurvivor in 2025
//  AntiRadarManager.swift
//

import SpriteKit

//MARK: - AntiRadarManager
final class AntiRadarManager {
    // MARK: - Dependencies
    private unowned let cameraNode: SKCameraNode

    // MARK: - Config
    private var count: Int
    private var radius: CGFloat
    private var period: TimeInterval
    private var clockwise: Bool
    private var pathTexture: SKTexture?
    private var droneTexture: SKTexture

    // MARK: - State
    private let root: SKNode
    private let orbitLayer: SKNode
    private let ringNode: SKSpriteNode?

    private var holders: [SKNode] = []
    private var drones: [SKSpriteNode] = []

    var isActive: Bool { root.parent != nil }

    // MARK: - Init
    init(camera: SKCameraNode,
         count: Int = 5,
         radius: CGFloat,
         period: TimeInterval = 1.8,
         clockwise: Bool = true,
         pathTexture: SKTexture? = SKTexture(image: .imgAntiRadarPath),
         droneTexture: SKTexture = SKTexture(image: .imgAntiRadar)
    ) {
        self.cameraNode   = camera
        self.count        = max(1, count)
        self.radius       = radius
        self.period       = period
        self.clockwise    = clockwise
        self.pathTexture  = pathTexture
        self.droneTexture = droneTexture

        let r = SKNode()
        r.name = "AntiRadarRoot"
        r.position = .zero
        r.zPosition = 6
        r.alpha = 0.0            
        self.root = r

        if let pathTexture {
            let ring = SKSpriteNode(texture: pathTexture)
            ring.name = "AntiRadarRing"
            ring.size = CGSize(width: radius * 2, height: radius * 2)
            ring.alpha = 0.0
            ring.blendMode = .add
            ring.zPosition = 0
            r.addChild(ring)
            self.ringNode = ring
        } else {
            self.ringNode = nil
        }
        let orbit = SKNode()
        orbit.name = "AntiRadarOrbit"
        orbit.zPosition = 1
        r.addChild(orbit)
        self.orbitLayer = orbit

        buildHoldersAndDrones()
    }

    // MARK: - Public API
    func start() {
        guard !isActive else { return }
        ensurePreparedForStart()
        cameraNode.addChild(root)
        animateRootAppear()
        animateRingAppear()
        animateDronesAppear()
        startOrbitSpin()
    }

    func stop(animated: Bool = true) {
        guard isActive else { return }
        stopOrbitSpin()
        animateDronesDisappear(animated: animated)
        animateRingDisappear(animated: animated)
        detachRootAfterAnimations()
    }

    /// Уничтожает конкретный дрон по ноде (из контакта/хит-теста).
    /// Возвращает true, если дронов не осталось — можно выключать буст на сцене.
    func handleDroneCollision(_ node: SKNode) -> Bool {
        guard let idx = drones.firstIndex(where: { $0 === node }) else { return false }

        let drone  = drones.remove(at: idx)
        let holder = holders.remove(at: idx)

        drone.removeAllActions()
        let flash = SKAction.group([
            .scale(to: Anim.explodeScale, duration: Anim.explodeDur * 0.5).eased(.easeOut),
            .fadeAlpha(to: 0.0, duration: Anim.explodeDur).eased(.easeIn)
        ])
        drone.run(.sequence([flash, .removeFromParent()]))

        if let parent = orbitLayer.parent {
            let ring = SKShapeNode(circleOfRadius: radius * 0.18)
            ring.lineWidth = 2
            ring.strokeColor = .white
            ring.fillColor = .clear
            ring.alpha = 0.9
            ring.zPosition = 10
            ring.blendMode = .add
            ring.position = holder.convert(drone.position, to: parent)
            parent.addChild(ring)

            let grow = SKAction.scale(to: 1.6, duration: 0.18).eased(.easeOut)
            let fade = SKAction.fadeOut(withDuration: 0.18).eased()
            ring.run(.sequence([.group([grow, fade]), .removeFromParent()]))
        }

        holder.removeFromParent()
        relayoutHoldersEvenly(animated: true)

        let depleted = drones.isEmpty
        if depleted { stop(animated: true) }
        return depleted
    }

    // MARK: - Live config updates
    func setRadius(_ newRadius: CGFloat) {
        guard newRadius > 0, abs(newRadius - radius) > .ulpOfOne else { return }
        radius = newRadius
        ringNode?.size = CGSize(width: radius * 2, height: radius * 2)
        for d in drones { d.position = CGPoint(x: radius, y: 0) }
    }

    func setPeriod(_ newPeriod: TimeInterval) {
        guard newPeriod > 0, newPeriod != period else { return }
        period = newPeriod
        if isActive { startOrbitSpin(restartOnly: true) }
    }

    func setClockwise(_ newClockwise: Bool) {
        guard newClockwise != clockwise else { return }
        clockwise = newClockwise
        let base = clockwise ? -(CGFloat.pi / 2) : (CGFloat.pi / 2)
        let extraLeft: CGFloat = -(.pi / 2)
        for d in drones { d.zRotation = base + extraLeft }
        if isActive { startOrbitSpin(restartOnly: true) }
    }

    func setCount(_ newCount: Int) {
        let c = max(1, newCount)
        guard c != count else { return }
        count = c
        rebuildHoldersAndDrones()
        
        if isActive {
            for d in drones {
                d.removeAllActions()
                d.alpha = 1.0
                let pulse = SKAction.sequence([
                    .scale(to: 1.06, duration: Anim.pulseUp).eased(),
                    .scale(to: 1.00, duration: Anim.pulseDown).eased()
                ])
                d.run(.repeatForever(pulse), withKey: "pulse")
            }
        }
    }
}

// MARK: - Build / Reset helpers
private extension AntiRadarManager {
    func buildHoldersAndDrones() {
        holders.removeAll()
        drones.removeAll()
        orbitLayer.removeAllChildren()

        let n = count
        let base = clockwise ? -(CGFloat.pi / 2) : (CGFloat.pi / 2)
        let extraLeft: CGFloat = -(.pi / 2)

        for i in 0..<n {
            let holder = SKNode()
            holder.name = "DroneHolder_\(i)"
            holder.zRotation = (2 * .pi / CGFloat(n)) * CGFloat(i)
            orbitLayer.addChild(holder)
            holders.append(holder)

            let drone = SKSpriteNode(texture: droneTexture)
            drone.name = "Drone_\(i)"
            drone.position = CGPoint(x: radius, y: 0)
            drone.zRotation = base + extraLeft
            drone.alpha = 0.0

            let body = SKPhysicsBody(texture: droneTexture, size: droneTexture.size())
            body.isDynamic = false
            body.affectedByGravity = false
            body.categoryBitMask = PC.drone
            body.contactTestBitMask = PC.rocket
            body.collisionBitMask = 0
            drone.physicsBody = body

            holder.addChild(drone)
            drones.append(drone)
        }
    }

    func rebuildHoldersAndDrones() {
        holders.forEach { $0.removeFromParent() }
        buildHoldersAndDrones()
    }

    /// Вызываем при каждом start(): если после прошлой сессии всё уничтожили, пересоберём.
    func ensurePreparedForStart() {
        if drones.count != count || holders.count != count || orbitLayer.children.isEmpty {
            rebuildHoldersAndDrones()
        }
        // сброс визуальных состояний
        root.alpha = 0.0
        ringNode?.alpha = 0.0
        ringNode?.setScale(0.95)
        for d in drones {
            d.removeAllActions()
            d.alpha = 0.0
            d.setScale(0.92)
            d.position = CGPoint(x: radius, y: 0)
        }
        orbitLayer.removeAllActions()
        orbitLayer.zRotation = 0
    }
}

// MARK: - Anim helpers
private extension AntiRadarManager {
    func animateRootAppear() {
        root.run(.fadeAlpha(to: 1.0, duration: Anim.appearDur))
    }

    func animateRingAppear() {
        guard let ring = ringNode else { return }
        ring.removeAllActions()
        let appear = SKAction.group([
            .fadeAlpha(to: 0.7, duration: Anim.appearDur).eased(),
            .scale(to: 1.0, duration: Anim.appearDur).eased()
        ])
        ring.run(appear)

        let breathe = SKAction.sequence([
            .scale(to: 1.025, duration: 0.8).eased(),
            .scale(to: 1.0, duration: 0.8).eased()
        ])
        ring.run(.repeatForever(breathe), withKey: "ringBreathe")
    }

    func animateDronesAppear() {
        for (i, d) in drones.enumerated() {
            let delay = SKAction.wait(forDuration: Anim.appearStagger * Double(i))
            let appear = SKAction.group([
                .fadeAlpha(to: 1.0, duration: Anim.appearDur).eased(),
                .scale(to: 1.0, duration: Anim.appearDur).eased()
            ])
            d.run(.sequence([delay, appear]))

            let pulse = SKAction.sequence([
                .scale(to: 1.06, duration: Anim.pulseUp).eased(),
                .scale(to: 1.00, duration: Anim.pulseDown).eased()
            ])
            d.run(.repeatForever(pulse), withKey: "pulse")
        }
    }

    func animateDronesDisappear(animated: Bool) {
        for (i, d) in drones.enumerated() {
            d.removeAction(forKey: "pulse")
            if animated {
                let delay = SKAction.wait(forDuration: Anim.stopStagger * Double(i))
                let out = SKAction.group([
                    .fadeOut(withDuration: Anim.stopDur).eased(),
                    .scale(to: 0.92, duration: Anim.stopDur).eased()
                ])
                d.run(.sequence([delay, out]))
            } else {
                d.alpha = 0.0
            }
        }
    }

    func animateRingDisappear(animated: Bool) {
        guard let ring = ringNode else { return }
        ring.removeAction(forKey: "ringBreathe")
        if animated {
            let out = SKAction.group([
                .fadeAlpha(to: 0.0, duration: Anim.stopDur).eased(),
                .scale(to: 0.95, duration: Anim.stopDur).eased()
            ])
            ring.run(out)
        } else {
            ring.alpha = 0.0
            ring.setScale(0.95)
        }
    }

    func detachRootAfterAnimations() {
        let detachDelay = SKAction.wait(
            forDuration: Anim.stopDur + Anim.stopStagger * Double(max(0, drones.count - 1))
        )
        root.run(.sequence([detachDelay, .fadeOut(withDuration: 0.1), .removeFromParent()]))
    }
}

// MARK: - Spin helpers
private extension AntiRadarManager {
    func startOrbitSpin(restartOnly: Bool = false) {
        let oneTurn: CGFloat = clockwise ? -(.pi * 2) : (.pi * 2)
        orbitLayer.removeAction(forKey: "antiRadarSpin")
        let accel = SKAction.rotate(byAngle: oneTurn / 8, duration: Anim.spinEaseIn).eased(.easeIn)
        let spin  = SKAction.repeatForever(.rotate(byAngle: oneTurn, duration: period).eased(.linear))
        if restartOnly {
            orbitLayer.run(spin, withKey: "antiRadarSpin")
        } else {
            orbitLayer.run(.sequence([accel, spin]), withKey: "antiRadarSpin")
        }
    }

    func stopOrbitSpin() {
        orbitLayer.removeAction(forKey: "antiRadarSpin")
    }
}

// MARK: - Layout
private extension AntiRadarManager {
    /// Равномерно разложить оставшиеся holders по окружности (опционально анимированно).
    func relayoutHoldersEvenly(animated: Bool) {
        guard holders.count > 1 else { return }
        let n = holders.count
        let step = 2 * .pi / CGFloat(n)

        for (i, holder) in holders.enumerated() {
            let target = step * CGFloat(i)
            holder.removeAllActions()

            if animated {
                let delay = SKAction.wait(forDuration: Anim.relayoutStagger * Double(i))
                let rot   = SKAction.rotate(toAngle: target,
                                            duration: Anim.relayoutDur,
                                            shortestUnitArc: true).eased()
                holder.run(.sequence([delay, rot]))
            } else {
                holder.zRotation = target
            }
            if let drone = holder.children.first as? SKSpriteNode {
                drone.removeAction(forKey: "relayoutBreath")
                let out = SKAction.move(to: CGPoint(x: radius * 1.035, y: 0),
                                        duration: 0.10).eased(.easeOut)
                let back = SKAction.move(to: CGPoint(x: radius, y: 0),
                                         duration: 0.12).eased(.easeIn)
                drone.run(.sequence([out, back]), withKey: "relayoutBreath")
            }
        }
    }
}

// MARK: - Anim constants
private struct Anim {
    static let appearStagger:   TimeInterval = 0.02
    static let appearDur:       TimeInterval = 0.14
    static let pulseUp:         TimeInterval = 0.12
    static let pulseDown:       TimeInterval = 0.16
    static let spinEaseIn:      TimeInterval = 0.25

    static let stopStagger:     TimeInterval = 0.02
    static let stopDur:         TimeInterval = 0.18

    static let explodeScale:    CGFloat      = 1.28
    static let explodeDur:      TimeInterval = 0.12

    static let relayoutDur:     TimeInterval = 0.50
    static let relayoutStagger: TimeInterval = 0.01
}
