//  Created for AirborneSurvivor in 2025
//  SkinManager.swift
//

import SwiftUI
import Combine

final class SkinManager: ObservableObject {
    @ObservedObject private var storage: StorageService = .shared
    
    @Published private(set) var skins: [Skin] = []
    
    private var purchasedSkinIDsString: String {
        get { storage.purchasedSkinIDsString }
        set {
            DispatchQueue.main.async { [weak self] in
                self?.storage.purchasedSkinIDsString = newValue
                self?.updateSkinsState()
            }
        }
    }
    
    init() {
        var purchased = Set(loadPurchasedSkinIDs())
        purchased.insert(1)
        savePurchasedSkinIDs(purchased)

        skins = generateSkins(purchased)

        if !purchased.contains(storage.selectedSkinID) {
            storage.selectedSkinID = 1
        }
        updateSkinsState()
    }
    
    var currentSelectedSkin: Skin? {
        skins.first(where: { $0.id == storage.selectedSkinID })
    }
    
    // MARK: - Публичные действия
    func buySkin(id: Int) {
        guard let index = skins.firstIndex(where: { $0.id == id }) else { return }
        let skin = skins[index]
        guard !skin.isPurchased else { return }
        guard storage.coinsCount >= skin.type.price else { return }
        
        storage.coinsCount -= skin.type.price
        skins[index].isPurchased = true
        
        var purchased = Set(loadPurchasedSkinIDs())
        purchased.insert(id)
        savePurchasedSkinIDs(purchased)
    }
    
    func selectSkin(id: Int) {
        guard let index = skins.firstIndex(where: { $0.id == id }) else { return }
        guard skins[index].isPurchased else { return }
        
        storage.selectedSkinID = id
        updateSkinsState()
    }
    
    // MARK: - Внутреннее
    private func generateSkins(_ purchasedSkinIDs: Set<Int>) -> [Skin] {
        PlaneType.allCases.map { type in
            let id = type.rawValue
            return Skin(
                id: id,
                type: type,
                state: .disabled,
                isPurchased: purchasedSkinIDs.contains(id)
            )
        }
    }
    
    private func updateSkinsState() {
        let selectedID = storage.selectedSkinID
        let coins = storage.coinsCount
        
        for i in skins.indices {
            skins[i].state = determineState(for: skins[i], selectedID: selectedID, coins: coins)
        }
        objectWillChange.send()
    }
    
    private func determineState(for skin: Skin, selectedID: Int, coins: Int) -> SkinState {
        if skin.id == selectedID {
            return .selected
        } else if skin.isPurchased {
            return .owned
        } else if lastPurchasedSkinID + 1 == skin.id {
            return .purchasable
        } else {
            return .disabled
        }
    }
    
    // MARK: - Сохранение/загрузка купленных скинов через CSV-строку
    private func loadPurchasedSkinIDs() -> [Int] {
        purchasedSkinIDsString
            .split(separator: ",")
            .compactMap { Int($0) }
    }
    
    private func savePurchasedSkinID(_ id: Int) {
        var set = Set(loadPurchasedSkinIDs())
        
        if set.insert(id).inserted {
            savePurchasedSkinIDs(set)
        }
    }
    
    private func savePurchasedSkinIDs(_ ids: Set<Int>) {
        let csv = ids.sorted().map(String.init).joined(separator: ",")
        purchasedSkinIDsString = csv
    }
    
    private var lastPurchasedSkinID: Int {
        loadPurchasedSkinIDs().max() ?? 1
    }
}
