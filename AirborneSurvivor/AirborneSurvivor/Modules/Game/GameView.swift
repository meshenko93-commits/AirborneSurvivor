//GameView.swift

import SwiftUI
import SpriteKit
import Combine

//MARK: - GameView
struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        BackgroundView()
            .overlay {
                if let scene = viewModel.scene, viewModel.sceneIsReady {
                    SpriteView(scene: scene)
                        .overlay(alignment: .top) {
                            header(type: .game)
                        }
                        .overlay(popupView)
                        .overlay {
                            if viewModel.showTutorial {
                                TutorialOverlayView(isPresented: $viewModel.showTutorial) {
                                    viewModel.tutorialIsDone()
                                }
                            }
                        }
                } else {
                    GameLoadingView()
                }
            }
            .animation(.default, value: viewModel.sceneIsReady)
            .ignoresSafeArea()
            .navigationBarHidden(true)
            .onAppear {
                viewModel.setupNewGame()
            }
    }
}

//MARK: - Content
extension GameView {
    private func header(type: HeaderType) -> some View {
        HeaderView(viewModel: viewModel.headerViewModel, type: type)
            .padding(.top, 20)
    }
    
    private var popupView: some View {
        PopupView(viewModel: viewModel.popupViewModel)
    }
}

struct GameView9931249_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
