//  CustomButton.swift

import SwiftUI

//MARK: - ButtonTemplate
struct ButtonTemplate: View {
    let image: ImageResource
    let size: CGFloat
    let action: () -> Void
    
    var body: some View {
        ButtonView {
            action()
        } view: {
            Image(image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: size)
        }
    }
}

//MARK: - ButtonView
struct ButtonView<Label>: View where Label: View {
    let action: () -> ()
    let label: Label
    
    init(action: @escaping () -> (), @ViewBuilder view: () -> Label) {
        self.action = action
        self.label = view()
    }
    
    var body: some View {
        Button(action: {
            action()
            SoundsManager.shared.playSound(.click)
        }) {
            label
        }
        .buttonStyle(CustomButtonStyle())
    }
}

private struct CustomButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}
