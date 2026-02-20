//  Created for AirborneSurvivor in 2025
//  CloudNode.swift
//

import SpriteKit

final class CloudNode: SKSpriteNode {
    private let textures: [String] = ["game_bg_cloud_1", "game_bg_cloud_2", "game_bg_cloud_3", "game_bg_cloud_4"]
    
    init() {
        let textureName = textures.randomElement()!
        let tex = SKTexture(imageNamed: textureName)
        super.init(texture: tex, color: .clear, size: tex.size())
        zPosition = 0
        alpha = 0.0
        run(.fadeAlpha(to: 1.0, duration: 0.4))
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
