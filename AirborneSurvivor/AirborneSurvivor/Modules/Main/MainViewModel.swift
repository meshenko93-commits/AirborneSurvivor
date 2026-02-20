//  Created for AirborneSurvivor in 2025
//  MainViewModel.swift
//

import SwiftUI
import Combine

//MARK: - MainViewModel
final class MainViewModel: ObservableObject {
    @Published var headerViewModel: HeaderViewModel = .init()
    
    @Published var route: Route = .none
            
    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()

    init() {
        setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        headerViewModel.events
            .sink { [weak self] event in self?.handleHeaderEvent(event) }
            .store(in: &cancellables)
    }
    
    private func handleHeaderEvent(_ event: HeaderEvents) {
        switch event {
            case .openSettings:
                navigate(to: .settings)
            case .openShop:
                navigate(to: .shop)
            case .openSkins:
                navigate(to: .skins)
            case .back:
                dismiss()
            case .pause:
                break
        }
    }

}

//MARK: - Public methods
extension MainViewModel {
    func navigate(to route: Route) {
        self.route = route
    }
    
    func dismiss() {
        self.route = .none
    }

    func start() {
        route = .game
    }
}
