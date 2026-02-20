//  Created for AirborneSurvivor in 2025
//  CGFloat+extension.swift
//

import Foundation

extension CGFloat {
    /// Возвращает кратчайший угол поворота (в радианах)
    /// между двумя углами, с диапазоном [-π, π].
    func shortestAngle(to: CGFloat) -> CGFloat {
        var delta = to - self
        while delta > .pi  { delta -= 2 * .pi }
        while delta < -.pi { delta += 2 * .pi }
        return delta
    }
}
