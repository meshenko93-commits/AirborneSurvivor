
//SkinView.swift

import SwiftUI
import Combine

//MARK: - SkinView
struct SkinView: View {
    @ObservedObject var viewModel: SkinViewModel
    
    var body: some View {
        ZStack {
            BackgroundView()
                .overlay(contentView)
                .overlay(popupView)
        }
        .transition(.fall(from: .top))
        .zIndex(1)
    }
}

extension SkinView {
    private func header(type: HeaderType) -> some View {
        HeaderView(viewModel: viewModel.headerViewModel, type: type)
    }
    
    private var popupView: some View {
        PopupView(viewModel: viewModel.popupViewModel)
    }
    
    private var contentView: some View {
        VStack {
            header(type: .other)
            Spacer()
            skinsView
            Spacer()
        }
        .padding(.top, 20)
    }
    
    private var skinsView: some View {
        VStack(spacing: 10) {
            ForEach(viewModel.skins.chunked(into: 2), id: \.first!.id) { row in
                HStack(spacing: 60) {
                    ForEach(row) { skin in
                        SkinItemButton(skin: skin) {
                            viewModel.handleSkin(skin)
                        }
                    }
                }
            }
        }
        .padding()
    }
}

struct SkinItemButton: View {
    var skin: Skin
    var action: () -> Void
    
    var body: some View {
        ButtonView {
            withAnimation { action() }
        } view: {
            ZStack {
                Image(skin.type.image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: Design.value(250))
                    .overlay {
                        Text("x\(skin.type.shopMultiplier.cleanString) speed".uppercased())
                            .font(Design.titleRacingSansOne(30))
                            .foregroundColor(.customBrown)
                            .offset(x: 40, y: -7)
                    }
                
                SkinButtonView(skin: skin)
                    .offset(x: 30, y: 35)
            }
        }
        .disabled(skin.state.isLocked)
    }
}

struct SkinButtonView: View {
    var skin: Skin
    
    var body: some View {
        Image(backgroundImage)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: Design.value(155))
            .overlay {
                Text(ownedText)
                    .font(Design.titleRacingSansOne(20))
                    .foregroundColor(.white)
                    .offset(y: -1)
            }
            .animation(.default, value: skin.state)
    }
    
    private var backgroundImage: ImageResource {
        switch skin.state {
            case .purchasable: return .btnBgNormal
            case .disabled:    return .btnBgLocked
            case .selected:    return .btnBgBlue
            case .owned:       return .btnBgSet
        }
    }
    
    private var ownedText: String {
        if skin.state == .purchasable {
            return skin.type.price.formattedString + " coins"
        } else {
            return skin.state.title.uppercased()
        }
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}

struct SkinView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
