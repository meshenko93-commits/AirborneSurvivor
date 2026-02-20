//StoreManager.swift

import UIKit
import StoreKit
import SwiftyStoreKit
import SwiftUI
import Combine

final class StoreManager: ObservableObject {
    static let shared: StoreManager = .init()
    
    @Published var isPurchaseProcessing: Bool = false
    
    var purchaseEvent: PassthroughSubject<ProductType?, Never> = .init()
    
    private init() {
        observeTransactions()
        
        SwiftyStoreKit.shouldAddStorePaymentHandler = { payment, product in
            return true
        }
    }
    
    private func observeTransactions() {
        SwiftyStoreKit.completeTransactions(atomically: true) { [weak self] purchases in
            self?.updatePurchases(purchases)
        }
    }
    
    func purchase(_ product: ProductType) {
        isPurchaseProcessing = true
        
        SwiftyStoreKit.purchaseProduct(product.id, quantity: 1, atomically: true) { [weak self] result in
            switch result {
                case .success(let purchase):
                    self?.updateStorage(product: product)
                    print("Purchase Success: \(purchase.productId)")
                case .error(let error):
                    self?.updateStorage(product: nil)
                    self?.handlePurchaseError(error)
                case .deferred(purchase: let purchase):
                    print("deffered id \(purchase.productId)")
            }
            self?.isPurchaseProcessing = false
        }
    }
    
    static func preload() {
        let _: StoreManager = .shared
    }
}

//MARK: - Private internal functions
private extension StoreManager {
    private func updateStorage(product: ProductType?) {
        purchaseEvent.send(product)
    }
    
    private func updatePurchases(_ purchases: [Purchase]) {
        for purchase in purchases {
            switch purchase.transaction.transactionState {
                case .purchased, .restored:
                    if purchase.needsFinishTransaction {
                        // Deliver content from server, then:
                        SwiftyStoreKit.finishTransaction(purchase.transaction)
                    } else {
                        //
                        if let type: ProductType = .init(id: purchase.productId) {
                            self.updateStorage(product:  type)
                        }
                    }
                    // Unlock content
                case .failed, .purchasing, .deferred:
                    break // do nothing
                @unknown default:
                    break
            }
        }
    }
    
    private func handlePurchaseError(_ skError: SKError) {
        switch skError.code {
            case .unknown: print("Unknown error. Please contact support")
            case .clientInvalid: print("Not allowed to make the payment")
            case .paymentCancelled: break
            case .paymentInvalid: print("The purchase identifier was invalid")
            case .paymentNotAllowed: print("The device is not allowed to make the payment")
            case .storeProductNotAvailable: print("The product is not available in the current storefront")
            case .cloudServicePermissionDenied: print("Access to cloud service information is not allowed")
            case .cloudServiceNetworkConnectionFailed: print("Could not connect to the network")
            case .cloudServiceRevoked: print("User has revoked permission to use this cloud service")
            default: print((skError as NSError).localizedDescription)
        }
    }
}
