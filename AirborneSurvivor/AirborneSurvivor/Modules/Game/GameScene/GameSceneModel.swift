//GameSceneModel.swift

import Foundation
import SwiftUI
import Combine

// MARK: - GameSceneModel
final class GameSceneModel {
    // MARK: - Publishers
    private(set) var scoreForGame = PassthroughSubject<Int, Never>()
    private var scoreTimerCancellable: AnyCancellable?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Constants
    let planeType: PlaneType
    let storage: StorageService = .shared
    
    // MARK: - Constants
    var nitroIsActive:  Bool = false
    var shieldIsActive: Bool = false
    var radarIsActive:  Bool = false
     
    // MARK: - Published vars
    @Published private(set) var lifesCount: Int
    @Published private(set) var scoreCount: Int
    @Published private(set) var nitroCount: Int
    @Published private(set) var shieldCount: Int
    @Published private(set) var radarCount: Int
    
    
    // MARK: - Init
    init(planeType: PlaneType) {
        self.planeType = planeType
        self.lifesCount = GameConstants.Stats.lifesForRound
        self.scoreCount = 0
        self.nitroCount = storage.nitroCount
        self.shieldCount = storage.shieldCount
        self.radarCount = storage.radarCount

        storage.events
            .sink { [weak self] in
                guard let self = self else { return }
                switch $0 {
                    case .nitroCountUpdated:  nitroCount = storage.nitroCount
                    case .shieldCountUpdated: shieldCount = storage.shieldCount
                    case .radarCountUpdated:  radarCount = storage.radarCount
                    default: break
                }
            }
            .store(in: &cancellables)
    }
}

// MARK: - Public Actions
extension GameSceneModel {
    func decreaseLifesCount() {
        lifesCount -= 1
    }
    
    func addScoreForDestroyedRocket() {
        scoreCount += 5
    }
    
    func stopScoreTimer() {
        scoreTimerCancellable?.cancel()
        scoreTimerCancellable = nil
    }
    
    func openGameOverPopup() {
        scoreForGame.send(scoreCount)
    }
    
    func useNitro() {
        nitroIsActive = true
        storage.nitroCount -= 1
    }
    
    func useShield() {
        shieldIsActive = true
        storage.shieldCount -= 1
    }
    
    func useRadar() {
        radarIsActive = true
        storage.radarCount -= 1
    }
}

// MARK: - Timer & Score Logic
extension GameSceneModel {
    func startScoreTimer() {
        stopScoreTimer()

        scoreTimerCancellable = Timer
            .publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.scoreCount += 1
            }
    }
}

//MARK: - GameSceneEvents
enum GameSceneEvents {
    case home
    case restart
    case backToGame
}
