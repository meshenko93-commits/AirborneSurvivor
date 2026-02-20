//MusicManager.swift

import Foundation
import SpriteKit
import AVFoundation
import SwiftUI

enum BackgroundSound: CaseIterable {
    case lobby
    
    var file: String {
        switch self {
        case .lobby:
            return "lobby.wav"
        }
    }
}

final class MusicManager: ObservableObject {
    static let shared: MusicManager = .init()
    
    @ObservedObject var storage = StorageService.shared
    
    @Published var isMusicEnabled: Bool = true

    private var backgroundMusicPlayer: AVAudioPlayer?

    private init() {
        initPlayer(&backgroundMusicPlayer, type: .lobby)
        isMusicEnabled = storage.musicEnable
    }
    
    private func initPlayer(_ player: inout AVAudioPlayer?, type: BackgroundSound) {
        guard let url = Bundle.main.url(forResource: type.file, withExtension: nil) else { return }
        player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = 0.2
        player?.numberOfLoops = -1
        player?.prepareToPlay()
    }
    
    func toggle() {
        if storage.musicEnable {
            storage.musicEnable = false
        } else {
            storage.musicEnable = true
        }
        update()
    }
    
    
    func update() {
        if storage.musicEnable {
            backgroundMusicPlayer?.play()
        } else {
            backgroundMusicPlayer?.stop()
        }
        isMusicEnabled = storage.musicEnable
    }
    
    static func preload() {
        let _ = MusicManager.shared
    }
}
