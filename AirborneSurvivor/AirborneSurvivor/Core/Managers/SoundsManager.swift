
//SoundsManager.swift

import Foundation
import SpriteKit
import AVFoundation
import SwiftUI

enum SoundName: String {
    case nitro
    case radar
    case shield
    case click
    case explosion
    case lobby
    case lose
    case win

    var file: String {
        self.rawValue
    }
}

final class SoundsManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared: SoundsManager = .init()
    
    @ObservedObject var storage = StorageService.shared
    
    @Published var isSoundEnabled: Bool = true
    
    private var soundPlayers: [AVAudioPlayer] = []
    
    private override init() {
        super.init()
        isSoundEnabled = storage.soundsEnable
    }
    
    func playSound(_ named: SoundName) {
        guard storage.soundsEnable,
              let path = Bundle.main.path(forResource: named.file, ofType: "wav") else { return }
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                let url = URL(fileURLWithPath: path)
                let soundPlayer = try AVAudioPlayer(contentsOf: url)
                soundPlayer.volume = 0.9
                soundPlayer.prepareToPlay()
                soundPlayer.delegate = self
                
                DispatchQueue.main.async {
                    soundPlayer.play()
                    self?.soundPlayers.append(soundPlayer)
                }
            } catch {
                print("Sound error:", error)
            }
        }
    }
    
    func toggle() {
        if storage.soundsEnable {
            storage.soundsEnable = false
        } else {
            storage.soundsEnable = true
        }
        isSoundEnabled = storage.soundsEnable
    }
    
    static func preload() {
        let _ = SoundsManager.shared
    }
    
    // MARK: - AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if let index = soundPlayers.firstIndex(of: player) {
            soundPlayers.remove(at: index)
        }
    }
}
