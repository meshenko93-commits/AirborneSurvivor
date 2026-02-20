//  Created for AirborneSurvivor in 2025
//  Skin.swift
//

import Foundation

// MARK: - Skin
struct Skin: Identifiable {
    let id: Int
    let type: PlaneType
    var state: SkinState
    var isPurchased: Bool
}

// MARK: - PlaneType
enum PlaneType: Int, CaseIterable {
    case plane1 = 1
    case plane2 = 2
    case plane3 = 3
    case plane4 = 4
    case plane5 = 5
    
    var image: String {
        switch self {
            case .plane1: return "shop_skin_1"
            case .plane2: return "shop_skin_2"
            case .plane3: return "shop_skin_3"
            case .plane4: return "shop_skin_4"
            case .plane5: return "shop_skin_5"
        }
    }
    
    var planeImage: String {
        switch self {
            case .plane1: return "img_plane_1"
            case .plane2: return "img_plane_2"
            case .plane3: return "img_plane_3"
            case .plane4: return "img_plane_4"
            case .plane5: return "img_plane_5"
        }
    }
    
    var shopMultiplier: Double {
        switch self {
            case .plane1: return 1.0
            case .plane2: return 1.5
            case .plane3: return 2.0
            case .plane4: return 3.0
            case .plane5: return 5.0
        }
    }
    
    var speedMultiplier: Double {
        switch self {
            case .plane1: return 1.0
            case .plane2: return 1.05
            case .plane3: return 1.1
            case .plane4: return 1.15
            case .plane5: return 1.2
        }
    }
    
    var turnRate: CGFloat {
        shopMultiplier * .pi
    }
    
    var price: Int { 1000 }
}

// MARK: - SkinState
enum SkinState: String {
    case purchasable
    case disabled
    case selected
    case owned
    
    var title: String {
        switch self {
        case .purchasable: return ""
        case .disabled:    return "locked"
        case .selected:    return "current"
        case .owned:       return "change"
        }
    }
    
    var isLocked: Bool {
        switch self {
            case .purchasable, .owned:
                return false
            case .disabled, .selected:
                return true
        }
    }
}
