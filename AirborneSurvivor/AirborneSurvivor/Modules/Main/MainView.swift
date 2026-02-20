//  MainView.swift

import SwiftUI
import Combine

//MARK: - MainView
struct MainView: View {
    @StateObject var viewModel: MainViewModel = .init()
    
    var body: some View {
        NavigationView {
            BackgroundView()
                .overlay(alignment: .center) {
                    contentView
                }
                .overlay(
                    Group {
                        switch viewModel.route {
                            case .settings:
                                SettingsView(viewModel: .init(headerViewModel: viewModel.headerViewModel))
                            case .shop:
                                ShopView(viewModel: .init(headerViewModel: viewModel.headerViewModel))
                            case .skins:
                                SkinView(viewModel: .init(headerViewModel: viewModel.headerViewModel))
                            default:
                                EmptyView()
                        }
                    }
                )
                .overlay {
                    NavigationLink(
                        "",
                        destination: GameView(viewModel: .init(headerViewModel: viewModel.headerViewModel)),
                        isActive: isPresenting(.game)
                    )
                }
                .ignoresSafeArea()
                .animation(.default, value: viewModel.route)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private func isPresenting(_ route: Route) -> Binding<Bool> {
        Binding(
            get: { viewModel.route == route },
            set: { if !$0 { viewModel.route = .none } }
        )
    }
}

//MARK: - Content
extension MainView {
    private func header(type: HeaderType) -> some View {
        HeaderView(viewModel: viewModel.headerViewModel, type: type)
    }
    
    private var contentView: some View {
        VStack {
            header(type: .main)
            Spacer()
            playButton
            Spacer()
        }
        .padding(.top, 20)
    }
    
    private var playButton: some View {
        ButtonTemplate(image: .btnPlay, size: 146) {
            viewModel.start()
        }
    }
}

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
