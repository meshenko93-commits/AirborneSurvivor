//GameViewModel.swift

import SwiftUI
import Combine

//MARK: - GameViewModel
final class GameViewModel: ObservableObject {
    @Published private(set) var headerViewModel: HeaderViewModel
    @Published private(set) var popupViewModel: PopupViewModel = .init()
    
    @Published private(set) var sceneIsReady = false
    @Published var showTutorial = false
    
    @Published private(set) var scene: GameScene?
    private var gameSceneViewModel: GameSceneModel = .init(planeType: .plane1)
    
    private let skinManager: SkinManager = .init()
    private let storage: StorageService = .shared
    
    private var cancellables: Set<AnyCancellable> = .init()
    
    init(headerViewModel: HeaderViewModel) {
        self.headerViewModel = headerViewModel
    }
    
    private func setupSubscriptions() {
        headerViewModel.events
            .filter({ $0 == .pause })
            .sink { [weak self] event in self?.handlePause() }
            .store(in: &cancellables)
        
        gameSceneViewModel.scoreForGame
            .sink { [weak self] score in self?.handleGameOver(with: score) }
            .store(in: &cancellables)
    }
    
    private func handlePopupEvents(_ event: PopupResult) {
        switch event {
            case .return:  scene?.setPause(false)
            case .restart: restartRound()
            case .exit:    headerViewModel.events.send(.back)
            default:       break
        }
    }
}

// MARK: - Public
extension GameViewModel {
    func setupNewGame() {
        Task { await recreateScene() }
    }
    
    func tutorialIsDone() {
        storage.tutorialIsActive = false
        showTutorial = false
        scene?.startGame()
    }
}

// MARK: - Setup
extension GameViewModel {
    private func handlePause() {
        scene?.setPause(true)
        setupPausePopup()
    }
    
    private func restartRound() {
        setupNewGame()
    }
            
    @MainActor
    private func recreateScene() async {
        sceneIsReady = false
        let newModel = setupSceneModel()
        setupSubscriptions()

        guard let loadedScene = try? await decodeScene() else { return }
        loadedScene.viewModel = newModel
        loadedScene.scaleMode = .aspectFill
        self.scene = loadedScene
        checkTutorialEnable()
        
        try? await Task.sleep(seconds: 0.5)
        sceneIsReady = true
    }
    
    private func decodeScene() async throws -> GameScene {
        try await Task.detached(priority: .userInitiated) { () -> GameScene in
            guard
                let url = Bundle.main.url(forResource: GameConstants.Resources.gameSceneName, withExtension: "sks"),
                let data = try? Data(contentsOf: url),
                let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data)
            else { throw NSError(domain: "Scene", code: 1) }
            
            unarchiver.setClass(GameScene.self, forClassName: "SKScene")
            unarchiver.requiresSecureCoding = false
            defer { unarchiver.finishDecoding() }
            
            guard let loadedScene = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? GameScene else {
                throw NSError(domain: "Scene", code: 2)
            }
            return loadedScene
        }.value
    }
    
    private func setupSceneModel() -> GameSceneModel {
        let type = skinManager.currentSelectedSkin?.type
        let newViewModel = GameSceneModel(planeType: type ?? .plane1)
        self.gameSceneViewModel = newViewModel
        return newViewModel
    }
    
    func checkTutorialEnable() {
        if storage.tutorialIsActive {
            showTutorial = true
        } else {
            scene?.startGame()
        }
    }
    
    private func handleGameOver(with score: Int) {
        storage.coinsCount += score
        setupGameOverPopup(with: score)
    }
}

// MARK: - Popup
extension GameViewModel {
    private func setupPausePopup() {
        popupViewModel.present(.pause())
            .sink { [weak self] event in self?.handlePopupEvents(event) }
            .store(in: &cancellables)
    }
    
    private func setupGameOverPopup(with score: Int) {
        let gameOverCfg = PopupConfig.gameOver(message: nil, score: score)
        
        popupViewModel.present(gameOverCfg)
            .sink { [weak self] event in self?.handlePopupEvents(event) }
            .store(in: &cancellables)
    }
}

extension Task where Success == Never, Failure == Never {
    static func sleep(seconds: Double) async throws {
        try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }
}
