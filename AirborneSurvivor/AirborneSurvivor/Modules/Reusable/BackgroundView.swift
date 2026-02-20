//BackgroundView.swift

import SwiftUI
import Combine

//MARK: - BackgroundView
struct BackgroundView: View {
    var body: some View {
        Image(.mainBg)
            .resizable()
            .ignoresSafeArea()
    }
}
