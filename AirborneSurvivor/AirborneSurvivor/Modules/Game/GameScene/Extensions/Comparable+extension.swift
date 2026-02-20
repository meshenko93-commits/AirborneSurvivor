//  Created for AirborneSurvivor in 2025
//  Comparable+extension.swift
//

import Foundation

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
