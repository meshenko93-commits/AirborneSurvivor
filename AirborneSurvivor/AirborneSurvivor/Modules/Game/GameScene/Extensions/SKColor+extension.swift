//  Created for AirborneSurvivor in 2025
//  SKColor+extension.swift
//

import SpriteKit

extension SKColor {
    func interpolate(to end: SKColor, progress: CGFloat) -> SKColor {
        let p = max(0, min(1, progress))
        var (r1, g1, b1, a1): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        var (r2, g2, b2, a2): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        end.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        
        return SKColor(
            red:   r1 + (r2 - r1) * p,
            green: g1 + (g2 - g1) * p,
            blue:  b1 + (b2 - b1) * p,
            alpha: a1 + (a2 - a1) * p
        )
    }
}
