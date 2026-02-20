//  Created for AirborneSurvivor in 2025
//  SkinViewModel.swift
//

import SwiftUI
import Combine

//MARK: - SkinViewModel
final class SkinViewModel: ObservableObject {
    @Published var popupViewModel: PopupViewModel = .init()
    @Published var headerViewModel: HeaderViewModel
    
    @Published var skins: [Skin]

    private let skinManager: SkinManager = .init()
    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()
    
    init(headerViewModel: HeaderViewModel) {
        self.headerViewModel = headerViewModel
        self.skins = skinManager.skins
        self.setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        skinManager.$skins
            .receive(on: RunLoop.main)
            .assign(to: &$skins)
    }
}

extension SkinViewModel {
    func handleSkin(_ skin: Skin) {
        if skin.isPurchased {
            skinManager.selectSkin(id: skin.id)
        } else {
            if storage.coinsCount >= skin.type.price {
                handleBuySkin(skin)
            } else {
                setupNotEnoughMoneyPopup()
            }
        }
    }
    
    func handleBuySkin(_ skin: Skin) {
        let text = "Do you want to buy the plane with \(skin.type.speedMultiplier.cleanString)x speed for \(skin.type.price) coins?"
        
        confirmPopup(text: text) { [weak self] result in
            if result == .confirm {
                self?.skinManager.buySkin(id: skin.id)
            }
        }
    }
}

extension SkinViewModel {
    private func setupNotEnoughMoneyPopup() {
        infoPopup(text: "You don’t have enough money to make a purchase.")
    }
    
    private func setupSuccessPurchasePopup() {
        infoPopup(text: "Your purchase was completed successfully.")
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
