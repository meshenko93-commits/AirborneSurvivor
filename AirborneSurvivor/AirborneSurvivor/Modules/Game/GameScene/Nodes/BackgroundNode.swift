//  Created for AirborneSurvivor in 2025
//  BackgroundView.swift
//

import SpriteKit
import SwiftUI

// MARK: - ParallaxBackgroundManager
final class ParallaxBackgroundManager {
    // MARK: - Weak refs
    private weak var sprite: SKSpriteNode?

    // MARK: - Geometry
    private let sceneSize: CGSize
    private let bgSize: CGSize

    // MARK: - Tuning
    /// Насколько сильно “дышит” фон. 0 — без эффекта, 1 — до геометрического предела.
    private var parallax: CGFloat
    /// Плавность схождения к цели (rate-independent). 0…1.
    private var smoothing: CGFloat

    // MARK: - State
    private var offset: CGPoint = .zero

    // MARK: - Init
    init(
        sprite: SKSpriteNode,
        sceneSize: CGSize = .init(width: 375, height: 812),
        bgSize: CGSize    = .init(width: 475, height: 912),
        parallax: CGFloat = 1.0,
        smoothing: CGFloat = 0.015
    ) {
        self.sprite = sprite
        self.sceneSize = sceneSize
        self.bgSize = bgSize
        self.parallax = parallax
        self.smoothing = smoothing
    }

    // MARK: - Public API
    /// Обновляет позицию фона. Вход — только направление стика ([-1…1]).
    /// - Parameters:
    ///   - rawInput: направление (dx,dy). Длина игнорируется.
    ///   - dt: delta time (секунды).
    ///   - cameraPosition: позиция камеры, если фон не является дочерним SKCameraNode.
    func update(withDirection rawInput: CGVector, dt: CGFloat, cameraPosition: CGPoint? = nil) {
        guard let sprite else { return }

        let dir = normalizedDirection(from: rawInput)
        let maxOffset = maxAvailableOffset()
        let target = clampedTargetOffset(for: dir, maxOffset: maxOffset)
        let k = smoothingWeight(perFrame: smoothing, dt: dt)
        offset = offset.lerp(to: target, t: k)

        applyOffset(offset, to: sprite, cameraPosition: cameraPosition)
    }

    /// Сброс смещения к центру.
    func reset() { offset = .zero }

    // MARK: - Internals
    /// Нормализуем вход и подавляем мелкий шум.
    private func normalizedDirection(from v: CGVector) -> CGVector {
        let len = hypot(v.dx, v.dy)
        guard len > 0.05 else { return .zero }
        let inv = 1 / max(len, 1)
        return CGVector(dx: v.dx * inv, dy: v.dy * inv)
    }

    /// Геометрический максимум смещения фона (чтобы края не уходили за видимую область).
    private func maxAvailableOffset() -> CGPoint {
        let maxX = max(0, (bgSize.width  - sceneSize.width)  * 0.5)
        let maxY = max(0, (bgSize.height - sceneSize.height) * 0.5)
        return CGPoint(x: maxX, y: maxY)
    }

    /// Целевой оффсет (в противоположную сторону движения) с учётом parallax и ограничений.
    private func clampedTargetOffset(for dir: CGVector, maxOffset: CGPoint) -> CGPoint {
        var target = CGPoint(
            x: -dir.dx * maxOffset.x * parallax,
            y: -dir.dy * maxOffset.y * parallax
        )
        target.x = clamp(target.x, -maxOffset.x, maxOffset.x)
        target.y = clamp(target.y, -maxOffset.y, maxOffset.y)
        return target
    }

    /// Преобразует «плавность» в вес шага, устойчивый к FPS.
    /// s — желаемая плавность за один кадр при 60 FPS (0…1).
    private func smoothingWeight(perFrame s: CGFloat, dt: CGFloat) -> CGFloat {
        let sClamped = clamp(s, 0, 1)
        let frames = max(dt, 0) * 60
        return 1 - pow(1 - sClamped, frames)
    }

    /// Применение смещения — либо в системе камеры, либо в сцене.
    private func applyOffset(
        _ offset: CGPoint,
        to sprite: SKSpriteNode,
        cameraPosition: CGPoint?
    ) {
        if sprite.parent is SKCameraNode {
            sprite.position = offset
        } else if let camPos = cameraPosition {
            sprite.position = camPos + offset
        } else {
            sprite.position = offset
        }
    }
}

struct GameView14r212441_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
