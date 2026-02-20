//
//  Int+extension.swift

import Foundation
import CoreGraphics

extension Numeric {
    func formattedString(maxFractionDigits: Int = 2, minFractionDigits: Int = 0) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.maximumFractionDigits = maxFractionDigits
        numberFormatter.minimumFractionDigits = minFractionDigits
        numberFormatter.groupingSeparator = " "
        numberFormatter.decimalSeparator = "."
        
        if let number = self as? NSNumber, let formattedString = numberFormatter.string(from: number) {
            return formattedString
        }
        return "\(self)"
    }
}

extension Int {
    var formattedString: String {
        formattedString(maxFractionDigits: 0, minFractionDigits: 0)
    }
}

extension Double {
    var formattedString: String {
        formattedString(maxFractionDigits: 0, minFractionDigits: 0)
    }
}

extension CGFloat {
    var formattedString: String {
        formattedString(maxFractionDigits: 0, minFractionDigits: 0)
    }
}
