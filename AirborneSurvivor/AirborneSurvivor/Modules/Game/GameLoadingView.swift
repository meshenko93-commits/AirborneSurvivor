//  Created for AirborneSurvivor in 2025
//  GameLoadingView.swift
//

import SwiftUI

// MARK: - GameLoadingView
struct GameLoadingView: View {
    @State private var rotation = 0.0
    @State private var appear = true

    var body: some View {
        BackgroundView()
            .overlay {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.white.opacity(0.2), .clear],
                                                 startPoint: .top, endPoint: .bottom))
                            .frame(width: 120, height: 120)
                            .blur(radius: 10)
                        
                        Circle()
                            .trim(from: 0, to: 0.75)
                            .stroke(AngularGradient(colors: [.white, .cyan, .white],
                                                    center: .center),
                                    style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 90, height: 90)
                            .rotationEffect(.degrees(rotation))
                            .animation(.linear(duration: 1.2).repeatForever(autoreverses: false),
                                       value: rotation)
                    }
                    Text("Loading...")
                        .font(Design.titleRacingSansOne(20))
                        .foregroundColor(.white)
                        .opacity(appear ? 1 : 0)
                        .animation(.easeInOut(duration: 0.5).delay(0.2), value: appear)
                }
                .scaleEffect(appear ? 1 : 0.85)
                .opacity(appear ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: appear)
            }
            .onAppear {
                rotation = 360
            }
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.4), value: appear)
    }
}
