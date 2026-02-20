//  Created for AirborneSurvivor in 2025
//   Halper.swift
//

import Foundation

// MARK: - Helper
@inline(__always)
func clamp<T: Comparable>(_ v: T, _ minV: T, _ maxV: T) -> T {
    max(minV, min(v, maxV))
}
