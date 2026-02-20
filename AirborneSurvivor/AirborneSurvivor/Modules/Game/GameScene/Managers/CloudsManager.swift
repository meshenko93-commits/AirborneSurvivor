//  Created for AirborneSurvivor in 2025
//  CloudsManager.swift
//

import SpriteKit

// MARK: - CloudsManager
final class CloudsManager {
    // Weak
    private weak var scene: SKScene?
    private weak var cameraNode: SKCameraNode?

    // Viewport (размер экрана в координатах сцены)
    private let viewportSize: CGSize

    // MARK: - Config
    private let spawnIntervalRange: ClosedRange<TimeInterval> = 0.5...1.5
    private let initialCountRange: ClosedRange<Int> = 2...5

    private let margin: CGFloat = 160
    private let speedRange: ClosedRange<CGFloat> = 10...30
    private let scaleRange: ClosedRange<CGFloat> = 0.7...1.3
    private let alphaRange: ClosedRange<CGFloat> = 0.6...1.0

    // MARK: - State
    private var running = false
    private var clouds: [CloudNode] = []
    private var actionKey: String { "clouds.spawn.loop.\(ObjectIdentifier(self))" }

    // сглажённое направление полёта (нормализованный вектор)
    private var lastDir: CGVector = .init(dx: 1, dy: 0)
    private let dirSmooth: CGFloat = 0.2

    // лог для отладки сторон/ячейки
    var debugLog: Bool = false

    // MARK: - Init
    init(scene: SKScene, camera: SKCameraNode? = nil, viewportSize: CGSize) {
        self.scene = scene
        self.cameraNode = camera
        self.viewportSize = viewportSize
    }

    // MARK: - Public API
    func start(initialDelay: TimeInterval = 0.0) {
        guard !running else { return }
        running = true
        seedInitialClouds()
        scheduleNextTick(after: initialDelay)
    }

    func stop() {
        running = false
        scene?.removeAction(forKey: actionKey)
    }

    func removeAll() {
        clouds.forEach { $0.removeAllActions(); $0.removeFromParent() }
        clouds.removeAll()
    }

    /// Зови КАЖДЫЙ кадр: передавай ИМЕННО скорость самолёта (plane.velocity), а не джойстик.
    func update(planeDirection raw: CGVector) {
        let len = max(hypot(raw.dx, raw.dy), 1e-5)
        let nx = raw.dx / len
        let ny = raw.dy / len

        lastDir.dx += (nx - lastDir.dx) * dirSmooth
        lastDir.dy += (ny - lastDir.dy) * dirSmooth

        let l2 = max(hypot(lastDir.dx, lastDir.dy), 1e-5)
        lastDir.dx /= l2
        lastDir.dy /= l2
    }

    // MARK: - Tick
    private func scheduleNextTick(after delay: TimeInterval? = nil) {
        guard running, let scene else { return }
        let waitDur: TimeInterval = delay ?? TimeInterval.random(in: spawnIntervalRange)

        let wait = SKAction.wait(forDuration: waitDur)
        let run  = SKAction.run { [weak self] in
            guard let self else { return }
            spawnForwardCloud()
            cullFarCloudsCircle()
            scheduleNextTick()
        }
        scene.run(.sequence([wait, run]), withKey: actionKey)
    }

    // MARK: - Initial seeding (2–5 в центральной ячейке)
    private func seedInitialClouds() {
        guard let scene else { return }
        let count = Int.random(in: initialCountRange)
        let centerRect = tileRect(ix: 0, iy: 0)

        for _ in 0..<count {
            let p = randomPoint(in: centerRect, inset: 40)
            let cloud = makeCloud(at: p)
            scene.addChild(cloud)
            clouds.append(cloud)
            runDrift(for: cloud)
        }
    }

    // MARK: - Forward spawning (ячейка по курсу)
    private func spawnForwardCloud() {
        guard let scene else { return }
        let ahead = forwardTileIndexByAngle(dir: lastDir)
        let rect = tileRect(ix: ahead.ix, iy: ahead.iy)

        if debugLog {
            print("Cloud spawn tile: (\(ahead.ix), \(ahead.iy)) dir=(\(String(format: "%.2f", lastDir.dx)), \(String(format: "%.2f", lastDir.dy)))")
        }
        let pos = randomPoint(in: rect, inset: 80)
        let cloud = makeCloud(at: pos)
        scene.addChild(cloud)
        clouds.append(cloud)

        runDrift(for: cloud)
    }

    // MARK: - Drift (только по X, финиш — за кругом)
    private func runDrift(for cloud: CloudNode) {
        let center = cameraCenter()
        let radius = cullingRadius()
        let dirX: CGFloat = (lastDir.dx >= 0) ? 1 : -1
        let speed = CGFloat.random(in: speedRange)

        let startX = cloud.position.x
        let finishX = center.x + (dirX > 0 ? (radius + margin) : -(radius + margin))

        let distance = abs(finishX - startX)
        let duration = TimeInterval(distance / max(speed, 1e-3))

        let moveX = SKAction.moveTo(x: finishX, duration: duration)
        moveX.timingMode = .easeInEaseOut
        cloud.run(moveX, withKey: "cloud.move")
    }

    // MARK: - Culling (за круг радиуса «2 экрана»)
    private func cullFarCloudsCircle() {
        let c = cameraCenter()
        let r = cullingRadius()
        let r2 = r * r

        clouds.removeAll { cloud in
            let dx = cloud.position.x - c.x
            let dy = cloud.position.y - c.y
            let dist2 = dx * dx + dy * dy
            guard dist2 > r2 else { return false }
            cloud.removeAllActions()
            cloud.removeFromParent()
            return true
        }
    }

    /// Радиус круга для удаления: «2 экрана по кругу».
    /// Берём диагональ вьюпорта как радиус (2 * halfDiagonal = diagonal).
    private func cullingRadius() -> CGFloat {
        hypot(viewportSize.width, viewportSize.height)
    }

    private func cameraCenter() -> CGPoint {
        cameraNode?.position ?? .zero
    }

    // MARK: - Direction → tile offset (угловой мэппинг, 8 направлений)
    private func forwardTileIndexByAngle(dir: CGVector) -> (ix: Int, iy: Int) {
        let angle = atan2(dir.dy, dir.dx)
        let sector = Int(round(angle / (.pi / 4)))
        let octant = ((sector % 8) + 8) % 8

        switch octant {
        case 0:  return ( 1,  0) // E
        case 1:  return ( 1,  1) // NE
        case 2:  return ( 0,  1) // N
        case 3:  return (-1,  1) // NW
        case 4:  return (-1,  0) // W
        case 5:  return (-1, -1) // SW
        case 6:  return ( 0, -1) // S
        case 7:  return ( 1, -1) // SE
        default: return ( 1,  0)
        }
    }

    // MARK: - Rect helpers (сеточная система 3×3 вокруг камеры)
    private func tileRect(ix: Int, iy: Int) -> CGRect {
        let c = cameraCenter()
        let base = CGRect(
            x: c.x - viewportSize.width  * 0.5,
            y: c.y - viewportSize.height * 0.5,
            width: viewportSize.width,
            height: viewportSize.height
        )
        return base.offsetBy(dx: CGFloat(ix) * viewportSize.width,
                             dy: CGFloat(iy) * viewportSize.height)
    }

    private func randomPoint(in rect: CGRect, inset: CGFloat) -> CGPoint {
        let r = rect.insetBy(dx: inset, dy: inset)
        return CGPoint(
            x: CGFloat.random(in: r.minX...r.maxX),
            y: CGFloat.random(in: r.minY...r.maxY)
        )
    }

    // MARK: - Cloud factory (минимальная версия)
    private func makeCloud(at position: CGPoint) -> CloudNode {
        let cloud = CloudNode()
        let names = ["game_bg_cloud_1", "game_bg_cloud_2", "game_bg_cloud_3", "game_bg_cloud_4"]

        if let name = names.randomElement() {
            let tex = SKTexture(imageNamed: name)
            cloud.texture = tex
            cloud.size = tex.size()
        }
        cloud.position = position
        cloud.alpha = CGFloat.random(in: alphaRange)
        cloud.setScale(CGFloat.random(in: scaleRange))
        cloud.zPosition = -1
        return cloud
    }
}








import SwiftUI
struct GameView1512412455555_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
