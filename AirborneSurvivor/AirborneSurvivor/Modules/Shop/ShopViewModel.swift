//  Created for AirborneSurvivor in 2025
//  ShopViewModel.swift
//

import SwiftUI
import Combine

//MARK: - ShopViewModel
final class ShopViewModel: ObservableObject {
    @Published var popupViewModel: PopupViewModel = .init()
    @Published var headerViewModel: HeaderViewModel
    
    @Published var storeManager = StoreManager.shared
    @Published var blockerIsActive: Bool = false
    @Published var page: Int = 0
    
    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()
    
    init(headerViewModel: HeaderViewModel) {
        self.headerViewModel = headerViewModel
        self.setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        cancellables.insert(storeManager.purchaseEvent.sink { [weak self] purchaseProduct in
            if let purchaseProduct {
                self?.storage.coinsCount += purchaseProduct.amount
                self?.setupSuccessPurchasePopup()
                SoundsManager.shared.playSound(.win)
            } else {
                self?.setupErrorPurchasePopup()
            }
        })
        storeManager.$isPurchaseProcessing
            .receive(on: RunLoop.main)
            .assign(to: &$blockerIsActive)
    }
}

extension ShopViewModel {
    func handleCoins(_ product: ProductType) {
        let text = "Do you really want to purchase \(product.amount) coins for $\((product.cost))?"
        
        confirmPopup(text: text) { [weak self] result in
            if result == .confirm {
                self?.storeManager.purchase(product)
            }
        }
    }
    
    func handleBoost(_ boost: BoostType) {
        if storage.coinsCount < boost.cost {
            setupNotEnoughMoneyPopup()
        } else if count(for: boost) >= boost.maxCount {
            setupMaxCountPopup()
        } else {
            let text = "Do you really want to purchase \(boost.discription) for \(boost.cost) coins?"
            
            confirmPopup(text: text) { [weak self] result in
                if result == .confirm {
                    self?.storage.coinsCount -= boost.cost
                    
                    switch boost {
                        case .shield: self?.storage.shieldCount += 1
                        case .nitro:  self?.storage.nitroCount += 1
                        case .radar:  self?.storage.radarCount += 1
                    }
                }
            }
        }
    }
    
    private func count(for type: BoostType) -> Int {
        switch type {
        case .shield: return storage.shieldCount
        case .nitro:  return storage.nitroCount
        case .radar:  return storage.radarCount
        }
    }
}

extension ShopViewModel {
    private func setupNotEnoughMoneyPopup() {
        infoPopup(text: "You don’t have enough money to make a purchase.")
    }
    
    private func setupMaxCountPopup() {
        infoPopup(text: "You can only purchase 3")
    }
    
    private func setupSuccessPurchasePopup() {
        infoPopup(text: "Your purchase was completed successfully.")
    }
    
    private func setupErrorPurchasePopup() {
        infoPopup(text: "Purchase failed.")
    }
    
    private func confirmPopup(text: String, completion: @escaping (PopupResult) -> Void) {
        popupViewModel.present(.confirm(message: text))
            .sink { result in completion(result) }
            .store(in: &cancellables)
    }
    
    private func infoPopup(text: String) {
        popupViewModel.present(.info(message: text))
            .sink { _ in }
            .store(in: &cancellables)
    }
}
