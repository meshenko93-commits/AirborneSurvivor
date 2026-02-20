//FallAnimationModifier.swift

import SwiftUI

extension AnyTransition {
    static var customCarousel: AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: CarouselAnimationModifier(isVisible: false, edge: .trailing),
                identity: CarouselAnimationModifier(isVisible: true,  edge: .trailing)
            ),
            removal: .modifier(
                active: CarouselAnimationModifier(isVisible: false, edge: .leading),
                identity: CarouselAnimationModifier(isVisible: true,  edge: .leading)
            )
        )
    }
}

// MARK: – Carousel Animation Modifier
struct CarouselAnimationModifier: ViewModifier {
    let isVisible: Bool
    let edge: Edge

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(x: isVisible
                    ? 0
                    : (edge == .trailing ? 150 : -150)
            )
            .animation(.easeInOut(duration: 0.35), value: isVisible)
    }
}

extension AnyTransition {
    static func fall(from edge: Edge) -> AnyTransition {
        AnyTransition.modifier(
            active: FallModifier(edge: edge, isAppearing: false),
            identity: FallModifier(edge: edge, isAppearing: true)
        )
    }
}

struct FallModifier: ViewModifier {
    let edge: Edge
    let isAppearing: Bool

    func body(content: Content) -> some View {
        content
            .offset(offset(for: edge, appearing: isAppearing))
            .opacity(isAppearing ? 1 : 0)
    }

    private func offset(for edge: Edge, appearing: Bool) -> CGSize {
        guard !appearing else { return .zero }
        switch edge {
        case .top: return CGSize(width: 0, height: -200)
        case .bottom: return CGSize(width: 0, height: 200)
        case .leading: return CGSize(width: -200, height: 0)
        case .trailing: return CGSize(width: 200, height: 0)
        }
    }
}
