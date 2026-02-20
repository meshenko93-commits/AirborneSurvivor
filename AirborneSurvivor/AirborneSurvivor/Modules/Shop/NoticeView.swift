//  Created for AirborneSurvivor in 2025
//  NoticeView.swift
//

import SwiftUI

struct NoticeView: View {
    var index: Int
    
    var body: some View {
        Image(.popupNoticeBg)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: Design.value(192))
            .overlay(alignment: .leading) {
                Text(text(for: index))
                    .font(Design.titleRacingSansOne(26))
                    .foregroundColor(.customBrown)
                    .offset(x: 25, y: 5)
            }
            .frame(width: Design.value(590), alignment: .trailing)
            .padding(.top, 20)
            .animation(.bouncy, value: index)
    }
    
    private func text(for index: Int) -> String {
        switch index {
            case 0: return "Coins"
            case 1: return "Boost"
            default: return ""
        }
    }
}
