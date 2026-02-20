
//ShopView.swift

import SwiftUI
import Combine

//MARK: - ShopView
struct ShopView: View {
    @ObservedObject var viewModel: ShopViewModel
    
    var body: some View {
        ZStack {
            BackgroundView()
                .overlay(contentView)
                .overlay(alignment: .top) {
                    NoticeView(index: viewModel.page)
                }
                .overlay(popupView)
            
            if viewModel.blockerIsActive {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .allowsHitTesting(true)
            }
        }
        .transition(.fall(from: .top))
        .zIndex(1)
    }
}

extension ShopView {
    private func header(type: HeaderType) -> some View {
        HeaderView(viewModel: viewModel.headerViewModel, type: type)
            .frame(width: Design.value(600))
    }
    
    private var popupView: some View {
        PopupView(viewModel: viewModel.popupViewModel)
    }
    
    private var contentView: some View {
        VStack {
            header(type: .other)
            Spacer()
            itemsTabsView
            Spacer()
        }
        .padding(.top, 20)
    }
    
    private var itemsTabsView: some View {
        ShopTabsView(
            currentPage: $viewModel.page,
            coinsAction: { product in viewModel.handleCoins(product) },
            boostAction: { boost in viewModel.handleBoost(boost) }
        )
    }
}

struct ShopTabsView: View {
    @ObservedObject private var storage = StorageService.shared
    
    @Binding var currentPage: Int
    
    var coinsAction: (ProductType) -> Void
    var boostAction: (BoostType) -> Void
    
    var body: some View {
        TabView(selection: $currentPage) {
            itemsView
                .tag(0)
                .frame(maxWidth: .infinity, alignment: .center)
            boostView
                .tag(1)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .never))
    }

    private var itemsView: some View {
        VStack(spacing: 15) {
            HStack(spacing: 60) {
                ShopItem(image: .shopCoins1) { coinsAction(.item1) }
                ShopItem(image: .shopCoins2) { coinsAction(.item2) }
            }
            ShopItem(image: .shopCoins3) { coinsAction(.item3) }
        }
    }
    
    private var boostView: some View {
        VStack(spacing: 15) {
            HStack(spacing: 60) {
                // SHIELD
                ShopItem(image: .shopBoosts1) {
                    boostAction(.shield)
                }
                .overlay(alignment: .topTrailing) {
                    counterBadge(count: count(for: .shield), type: .shield)
                }
                
                // NITRO
                ShopItem(image: .shopBoosts2) {
                    boostAction(.nitro)
                }
                .overlay(alignment: .topTrailing) {
                    counterBadge(count: count(for: .nitro), type: .nitro)
                }
            }
            
            // RADAR
            ShopItem(image: .shopBoosts3) {
                boostAction(.radar)
            }
            .overlay(alignment: .topTrailing) {
                counterBadge(count: count(for: .radar), type: .radar)
            }
        }
    }
}

// MARK: - Helpers
private extension ShopTabsView {
    func count(for type: BoostType) -> Int {
        switch type {
        case .shield: return storage.shieldCount
        case .nitro:  return storage.nitroCount
        case .radar:  return storage.radarCount
        }
    }
    
    func counterBadge(count: Int, type: BoostType) -> some View {
        Text("\(count)/\(type.maxCount)")
            .font(Design.titleRacingSansOne(16))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.customBrown.opacity(0.65))
                    .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
            )
    }
}

struct ShopItem: View {
    let image: ImageResource
    var action: () -> Void

    var body: some View {
        ButtonView {
            action()
        } view: {
            Image(image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: Design.value(103))
        }
    }
}


struct ShopView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
