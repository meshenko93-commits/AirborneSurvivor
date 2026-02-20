//  Design.swift
//

import SwiftUI

enum Design {
    static let baseUnit: CGFloat = UIScreen.main.bounds.height / 375
    
    static func titleRacingSansOne(_ size: CGFloat) -> Font {
        .racingSansOne(size: size * baseUnit)
    }

    static func value(_ value: CGFloat) -> CGFloat {
        value * baseUnit
    }
    
    static func size(_ value: CGSize) -> CGSize {
        .init(width: value.width * baseUnit, height: value.height * baseUnit)
    }
}
