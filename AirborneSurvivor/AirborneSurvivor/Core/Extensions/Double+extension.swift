//  Created for AirborneSurvivor in 2025
//  Double+extension.swift
//

import Foundation

extension Double {
    var cleanString: String {
        let intPart = Int(self)
        return self == Double(intPart) ? "\(intPart)" : String(format: "%.1f", self)
    }
}
