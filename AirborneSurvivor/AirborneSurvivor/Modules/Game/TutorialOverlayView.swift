//  Created for AirborneSurvivor in 2025
//  TutorialOverlayView.swift
//

import SwiftUI

//MARK: - TutorialOverlayView
struct TutorialOverlayView: View {
    @Binding var isPresented: Bool
    
    var topText:    String = "DRAG THE SCREEN TO STEER THE AIRPLANE"
    var middleText: String = "TAP TO START"
    var bottomText: String = "AVOID MISSILES AT ALL COST"
    
    var onTap: () -> Void = {}

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Rectangle()
                    .fill(.black.opacity(0.6))
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Text(topText)
                        .font(Design.titleRacingSansOne( min(max(16, geo.size.minSide * 0.06), 28) ))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.bottom, geo.size.height * 0.12)

                    Text(middleText)
                        .font(Design.titleRacingSansOne( min(max(22, geo.size.minSide * 0.09), 36) ))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.bottom, geo.size.height * 0.12)

                    Text(bottomText)
                        .font(Design.titleRacingSansOne( min(max(16, geo.size.minSide * 0.06), 28) ))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isPresented = false
                }
                onTap()
            }
            .transition(.scale(scale: 0.96).combined(with: .opacity))
            .animation(.easeInOut(duration: 0.2), value: isPresented)
        }
        .ignoresSafeArea()
        .allowsHitTesting(true)
    }
}

private extension CGSize {
    var minSide: CGFloat { min(width, height) }
}
