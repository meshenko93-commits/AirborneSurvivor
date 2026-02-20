//  Created for AirborneSurvivor in 2025
//  SettingsViewModel.swift
//

import SwiftUI
import Combine

//MARK: - SettingsViewModel
final class SettingsViewModel: ObservableObject {
    @Published var headerViewModel: HeaderViewModel
    @Published var utilityRoute: UtilityRoute = .none
    
    @Published var isSoundOn: Bool
    @Published var isMusicOn: Bool
    
    private let musicService: MusicManager
    private let soundsService: SoundsManager
    private let storage: StorageService
    
    init(
        musicService: MusicManager = .shared,
        soundsService: SoundsManager = .shared,
        storage: StorageService = .shared,
        headerViewModel: HeaderViewModel
    ) {
        self.musicService = musicService
        self.soundsService = soundsService
        self.storage = storage
        self.isSoundOn = storage.soundsEnable
        self.isMusicOn = storage.musicEnable
        self.headerViewModel = headerViewModel
    }
    
    func toggleSound() {
        isSoundOn.toggle()
        soundsService.toggle()
    }
    
    func toggleMusic() {
        isMusicOn.toggle()
        musicService.toggle()
    }
    
    func openUtility(_ route: UtilityRoute) {
        self.utilityRoute = route
    }
}
