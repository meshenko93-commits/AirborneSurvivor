//ProductType.swift

import Foundation

//MARK: - ProductType
enum ProductType: CaseIterable, Codable, Identifiable {
    case item1
    case item2
    case item3
    
    init?(id: String) {
        switch id {
        case PurchaseIdentifiers.get_1000.rawValue:
            self = .item1
        case PurchaseIdentifiers.get_3000.rawValue:
            self = .item2
        case PurchaseIdentifiers.get_5000.rawValue:
            self = .item3
        default:
            return nil
        }
    }
    
    var shopImage: String {
        switch self {
            case .item1:
                return "shop_coins_1"
            case .item2:
                return "shop_coins_2"
            case .item3:
                return "shop_coins_3"
        }
    }
    
    var amount: Int {
        switch self {
        case .item1:
            return 1000
        case .item2:
            return 3000
        case .item3:
            return 5000
        }
    }
    
    var cost: Double {
        switch self {
        case .item1:
            return 0.99
        case .item2:
            return 1.99
        case .item3:
            return 3.99
        }
    }
    
    var id: String {
        switch self {
        case .item1:
            return PurchaseIdentifiers.get_1000.rawValue
        case .item2:
            return PurchaseIdentifiers.get_3000.rawValue
        case .item3:
            return PurchaseIdentifiers.get_5000.rawValue
        }
    }
}
