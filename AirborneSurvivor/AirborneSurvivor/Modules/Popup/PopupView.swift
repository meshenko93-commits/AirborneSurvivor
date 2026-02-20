//  Created for AirborneSurvivor in 2025
//  PopupView.swift
//

import SwiftUI
import Combine

//MARK: - PopupViewModel
final class PopupViewModel: ObservableObject {
    @Published var config: PopupConfig? = nil
    @Published var isPresented: Bool = false
    
    private var responseSubject: PassthroughSubject<PopupResult, Never>?
    
    func present(_ config: PopupConfig) -> AnyPublisher<PopupResult, Never> {
        self.config = config
        setPopupPresented(true)
        
        let subject = PassthroughSubject<PopupResult, Never>()
        self.responseSubject = subject
        return subject
            .handleEvents(receiveCancel: { [weak self] in self?.dismiss(send: .cancel) })
            .eraseToAnyPublisher()
    }
    
    func confirm(with result: PopupResult) {
        dismiss(send: result)
    }
    
    private func dismiss(send result: PopupResult) {
        setPopupPresented(false)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            self.responseSubject?.send(result)
            self.responseSubject = nil
            withAnimation(nil) { self.config = nil }
        }
    }
    
    private func setPopupPresented(_ isActive: Bool) {
        withAnimation(.easeInOut(duration: 0.2)) { [weak self] in
            self?.isPresented = isActive
        }
    }
}

struct PopupView: View {
    @ObservedObject var viewModel: PopupViewModel
    
    @State private var text: String = ""
    
    private var isVisible: Bool {
        viewModel.isPresented && viewModel.config != nil
    }

    var body: some View {
        ZStack {
            if isVisible {
                blurBackground
                    .transition(.opacity)
                    .ignoresSafeArea()
                    .zIndex(0)
            }
            if let cfg = viewModel.config, isVisible {
                card(cfg)
                    .padding(.horizontal, 37)
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
                    .zIndex(1)
            }
        }
    }
}

private extension PopupView {
    var blurBackground: some View {
        AdjustableBlur(style: .systemMaterial, intensity: 0.25)
            .overlay(Color.black.opacity(0.34))
    }
    
    func card(_ cfg: PopupConfig) -> some View {
        ZStack {
            cardForKind(cfg.kind)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: Design.value(264))
            VStack(alignment: .center, spacing: 3) {
                titleView(cfg)
                buttonsRow(cfg)
            }
            .padding(.top, Design.value(25))
        }
        .frame(height: Design.value(230))
    }

    @ViewBuilder
    func titleView(_ cfg: PopupConfig) -> some View {
        HStack(spacing: 10) {
            if let iconImage = cfg.icon {
                Spacer(minLength: 0)
                
                iconImage
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: Design.value(24))
                    .offset(y: 30)
            }
            if let score = cfg.score, let color = cfg.messageColor {
                Text(score.formattedString)
                    .font(Design.titleRacingSansOne(30))
                    .foregroundColor(color)
                    .frame(height: Design.value(80))
                    .offset(y: 28)
                
                Spacer(minLength: 0)
            }
            if let message = cfg.message, let color = cfg.messageColor {
                Text(message)
                    .font(Design.titleRacingSansOne(18))
                    .foregroundColor(color)
                    .frame(width: Design.value(150), height: Design.value(100), alignment: .leading)
                    .padding(.leading, Design.value(30))
                    .padding(.top, Design.value(10))
            }
        }
    }
    
    func cardForKind(_ kind: PopupKind) -> Image {
        switch kind {
            case .info, .confirm:
                return .init(.popupBuyBg)
            case .pause:
                return .init(.popupPause)
            case .gameOver:
                return .init(.popupWin)
        }
    }
    
    func buttonsRow(_ cfg: PopupConfig) -> some View {
        VStack(spacing: 10) {
            ForEach(cfg.buttons) { button in
                ButtonView {
                    viewModel.confirm(with: button.result)
                } view: {
                    Image(.btnBgNormal)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: Design.value(155))
                        .overlay {
                            Text(button.title)
                                .font(Design.titleRacingSansOne(20))
                                .foregroundColor(.white)
                                .offset(y: -1)
                        }
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
}

struct MainView444_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
