//  Created for AirborneSurvivor in 2025
//  SKAction+extension.swift
//

import SpriteKit

// MARK: - Timing helper
extension SKAction {
    func eased(_ mode: SKActionTimingMode = .easeInEaseOut) -> SKAction {
        self.timingMode = mode
        return self
    }
}
