//  Created for AirborneSurvivor in 2025
//  BoostType.swift
//

import Foundation

enum BoostType {
    case shield
    case nitro
    case radar
    
    var shopImage: String {
        switch self {
            case .shield:
                return "shop_boosts_1"
            case .nitro:
                return "shop_boosts_2"
            case .radar:
                return "shop_boosts_3"
        }
    }
    
    var infoImage: String {
        switch self {
            case .shield:
                return "info_shield"
            case .nitro:
                return "info_nitro"
            case .radar:
                return "info_radar"
        }
    }
    
    var discription: String {
        switch self {
            case .shield:
                return "SHIELD"
            case .nitro:
                return "NITRO"
            case .radar:
                return "ANTI RADAR"
        }
    }
    
    var cost: Int {
        switch self {
            case .shield, .nitro:
                return 500
            case .radar:
                return 1000
        }
    }
    
    var maxCount: Int {
        3
    }
}
