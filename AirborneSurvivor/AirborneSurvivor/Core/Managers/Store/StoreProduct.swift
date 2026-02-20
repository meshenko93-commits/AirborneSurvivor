//StoreProduct.swift

import Foundation

struct StoreProduct: Codable {
    var id: String
    var priceString: String
    var currency: String
    var productType: ProductType
}
