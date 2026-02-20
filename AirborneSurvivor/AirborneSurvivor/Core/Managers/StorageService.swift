
//StorageService.swift

import Foundation
import SwiftUI
import Combine

enum StorageServiceEvents {
    case coinsCountUpdated
    case nitroCountUpdated
    case shieldCountUpdated
    case radarCountUpdated
}

final class StorageService: ObservableObject {
    static let shared: StorageService = .init()
    
    var events: PassthroughSubject<StorageServiceEvents, Never> = .init()
    private init() {}
    
    @AppStorage("sounds_enable") var soundsEnable: Bool = true {
        didSet { objectWillChange.send() }
    }
    @AppStorage("music_enable") var musicEnable: Bool = true {
        didSet { objectWillChange.send() }
    }
    @AppStorage("buttons_is_enable") var buttonsIsEnable: Bool = true
    
    
    @AppStorage("win_sum") var winSum: Double = 0
    
    
    @AppStorage("purchasedSkinIDs") var purchasedSkinIDsString: String = "1"

    @AppStorage("selectedSkinID") var selectedSkinID: Int = 1
    
    @AppStorage("tutorialIsActive") var tutorialIsActive: Bool = true
    
    
    @AppStorage("coins_count") var coinsCount: Int = 0 {
        didSet { events.send(.coinsCountUpdated); objectWillChange.send() }
    }
    @AppStorage("nitro_count") var nitroCount: Int = 0 {
        didSet { events.send(.nitroCountUpdated); objectWillChange.send() }
    }
    @AppStorage("shield_count") var shieldCount: Int = 0 {
        didSet { events.send(.shieldCountUpdated); objectWillChange.send() }
    }
    @AppStorage("radar_count") var radarCount: Int = 0 {
        didSet { events.send(.radarCountUpdated); objectWillChange.send() }
    }
}

//MARK: - Preload
extension StorageService {
    static func preload() {
        let _ = SoundsManager.shared
    }
}
