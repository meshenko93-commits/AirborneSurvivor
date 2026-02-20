//TimeInterval + extension.swift

import Foundation

extension TimeInterval {
    var formattedTime: String {
        let seconds = Int(self) % 60
        let minutes = (Int(self) / 60) % 60
        
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
