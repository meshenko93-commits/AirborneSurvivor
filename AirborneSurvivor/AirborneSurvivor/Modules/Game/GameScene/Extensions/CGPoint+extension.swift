//  Created for AirborneSurvivor in 2025
//  CGPoint+extension.swift
//

import Foundation

extension CGPoint {
    static func + (l: CGPoint, r: CGPoint) -> CGPoint {
        .init(x: l.x + r.x, y: l.y + r.y)
    }

    func lerp(to: CGPoint, t: CGFloat) -> CGPoint {
        .init(x: x + (to.x - x) * t,
              y: y + (to.y - y) * t)
    }
    
    func distance(to p: CGPoint) -> CGFloat {
        let dx = x - p.x, dy = y - p.y
        return sqrt(dx*dx + dy*dy)
    }
}
