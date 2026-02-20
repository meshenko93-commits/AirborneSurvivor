//HeaderView.swift

import SwiftUI
import Combine

//MARK: - HeaderViewModel
final class HeaderViewModel: ObservableObject {
    @Published var coinsCount: Int
    
    private let storage = StorageService.shared

    private(set) var events: PassthroughSubject<HeaderEvents, Never> = .init()
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        coinsCount = storage.coinsCount
    }
    
    func setupSubscription() {
        storage.events
            .filter { $0 == .coinsCountUpdated }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.coinsCount = self?.storage.coinsCount ?? 0
            }
            .store(in: &cancellables)
    }
    
    func didTapShop() {
        events.send(.openShop)
    }
    
    func didTapSkins() {
        events.send(.openSkins)
    }
    
    func didTapSettings() {
        events.send(.openSettings)
    }
    
    func didTapPause() {
        events.send(.pause)
    }
    
    func didTapBack() {
        events.send(.back)
    }
}

//MARK: - HeaderView
struct HeaderView: View {
    @ObservedObject var viewModel: HeaderViewModel
        
    let type: HeaderType
    
    var body: some View {
        content
            .overlay {
                balance
            }
            .onAppear { viewModel.setupSubscription() }
    }
}

//MARK: - Content
extension HeaderView {
    @ViewBuilder
    private var content: some View {
        HStack(spacing: Design.value(20)) {
            switch type {
                case .main:
                    settingsButton
                    Spacer()
                    skinsButton
                    shopButton
                case .other:
                    backButton
                case .game:
                    pauseButton
            }
        }
        .frame(width: Design.value(600))
    }
    
    private var settingsButton: some View {
        ButtonTemplate(image: .btnSettings, size: Design.value(50)) {
            viewModel.didTapSettings()
        }
    }
    
    private var skinsButton: some View {
        ButtonTemplate(image: .btnSkins, size: Design.value(50)) {
            viewModel.didTapSkins()
        }
    }
    
    private var shopButton: some View {
        ButtonTemplate(image: .btnShop, size: Design.value(50)) {
            viewModel.didTapShop()
        }
    }
    
    private var backButton: some View {
        ButtonTemplate(image: .btnLeft, size: Design.value(50)) {
            viewModel.didTapBack()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var pauseButton: some View {
        ButtonTemplate(image: .btnPause, size: Design.value(50)) {
            viewModel.didTapPause()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var balance: some View {
        Image(.imgBalanceBg)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(maxWidth: Design.value(144), maxHeight: Design.value(50))
            .overlay {
                Text(viewModel.coinsCount.formattedString + "")
                    .font(Design.titleRacingSansOne(20))
                    .foregroundColor(.white)
                    .frame(width: Design.value(70), alignment: .leading)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .offset(x: 20, y: 0)
            }
    }
}

//MARK: - HeaderType
enum HeaderType {
    case main
    case game
    case other
}

//MARK: - HeaderEvents
enum HeaderEvents {
    case openSettings
    case openShop
    case openSkins
    case pause
    case back
}

struct MainVi312ew_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
