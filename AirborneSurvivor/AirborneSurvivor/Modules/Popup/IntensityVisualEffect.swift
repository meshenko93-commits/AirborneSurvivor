//  Created for AirborneSurvivor in 2025
//  IntensityVisualEffect.swift
//

import SwiftUI
import UIKit

final class IntensityVisualEffect: UIVisualEffectView {
    private var animator: UIViewPropertyAnimator?
    private let blurEffect: UIBlurEffect

    init(style: UIBlurEffect.Style, intensity: CGFloat) {
        self.blurEffect = UIBlurEffect(style: style)
        super.init(effect: nil)

        let animator = UIViewPropertyAnimator(duration: 1, curve: .linear) { [weak self] in
            self?.effect = self?.blurEffect
        }
        animator.pausesOnCompletion = true
        animator.fractionComplete = max(0, min(1, intensity))
        self.animator = animator
    }

    required init?(coder: NSCoder) { fatalError() }

    func setIntensity(_ value: CGFloat) {
        animator?.fractionComplete = max(0, min(1, value))
    }
}

struct AdjustableBlur: UIViewRepresentable {
    var style: UIBlurEffect.Style = .systemUltraThinMaterial
    var intensity: CGFloat // 0...1

    func makeUIView(context: Context) -> IntensityVisualEffect {
        IntensityVisualEffect(style: style, intensity: intensity)
    }

    func updateUIView(_ uiView: IntensityVisualEffect, context: Context) {
        uiView.setIntensity(intensity)
    }
}
