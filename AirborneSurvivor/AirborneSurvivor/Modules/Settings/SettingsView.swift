//  Created for AstroPupRush in 2025
//  SettingsView.swift
//

import SwiftUI
import Combine

//MARK: - SettingsView
struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        BackgroundView()
            .overlay(contentView)
            .fullScreenCover(isPresented: isPresenting(.share), content: {
                ActivityView(text: Links.appId.rawValue)
            })
            .fullScreenCover(isPresented: isPresenting(.contact), content: {
                SafariWebView(url: .init(string: Links.contactUs.rawValue)!)
            })
            .fullScreenCover(isPresented: isPresenting(.privacy), content: {
                SafariWebView(url: .init(string: Links.privacyPolicy.rawValue)!)
            })
            .transition(.fall(from: .top))
    }
    
    private func isPresenting(_ route: UtilityRoute) -> Binding<Bool> {
        Binding(
            get: { viewModel.utilityRoute == route },
            set: { if !$0 { viewModel.utilityRoute = .none } }
        )
    }
}

extension SettingsView {
    private func header(type: HeaderType) -> some View {
        HeaderView(viewModel: viewModel.headerViewModel, type: type)
    }
    
    private var contentView: some View {
        VStack {
            header(type: .other)
            Spacer()
            soundsView
            Spacer()
            utilityView
        }
        .padding(.vertical, 20)
        .frame(width: Design.value(600))
    }
    
    private var soundsView: some View {
        HStack(spacing: 60) {
            ToggleButtonView(
                isOn: viewModel.isMusicOn,
                onImage: .btnMusicOn,
                offImage: .btnMusicOff
            ) {
                viewModel.toggleMusic()
            }
            ToggleButtonView(
                isOn: viewModel.isSoundOn,
                onImage: .btnSoundOn,
                offImage: .btnSoundOff
            ) {
                viewModel.toggleSound()
            }
        }
    }

    private var utilityView: some View {
        HStack(spacing: Design.value(20)) {
            UtilityButton(imageName: .btnPrivacy) {
                viewModel.openUtility(.privacy)
            }
            Spacer()
            UtilityButton(imageName: .btnShare) {
                viewModel.openUtility(.share)
            }
            Spacer()
            UtilityButton(imageName: .btnContact) {
                viewModel.openUtility(.contact)
            }
        }
    }
}

private struct UtilityButton: View {
    let imageName: ImageResource
    let action: () -> Void

    var body: some View {
        ButtonView {
            action()
        } view: {
            Image(imageName)
                .resizable()
                .frame(width: Design.value(155), height: Design.value(50))
        }
    }
}

struct ToggleButtonView: View {
    let isOn: Bool
    let onImage: ImageResource
    let offImage: ImageResource
    let action: () -> Void
    
    var body: some View {
        ButtonView {
            action()
        } view: {
            Image(isOn ? onImage : offImage)
                .resizable()
                .frame(width: Design.value(50), height: Design.value(48))
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
