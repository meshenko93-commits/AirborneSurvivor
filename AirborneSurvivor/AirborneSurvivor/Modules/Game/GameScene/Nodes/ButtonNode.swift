//ButtonNode.swift

import SpriteKit

class ButtonNode: SKSpriteNode {
    private let soundsManager = SoundsManager.shared

    var tapAction: (() -> Void)?
    var action: (() -> Void)?
    
    init(texture: SKTexture, text: String = "") {
        super.init(texture: texture, color: .clear, size: texture.size())
        isUserInteractionEnabled = true
        text != "" ? setupLabel(text) : ()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        isUserInteractionEnabled = true
    }
    
    private func setupLabel(_ text: String) {
        let labelText = SKLabelNode(text: text)
        labelText.position = .init(x: 0, y: 0)
        labelText.fontName = GameConstants.Resources.fontName
        labelText.fontSize = 22
        labelText.fontColor = .white
        labelText.horizontalAlignmentMode = .center
        labelText.verticalAlignmentMode = .center
        self.addChild(labelText)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        tapAction?()
        soundsManager.playSound(.click)
        alpha = 0.5
    }
//
//    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
//        guard let name = self.name?.lowercased(), name.contains(Name.controller) else { return }
//        guard let touch = touches.first else { return }
//        let touchLocation = touch.location(in: self)
//
//        if !contains(touchLocation) {
//            alpha = 1.0
//            action?()
//        }
//    }
//
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        alpha = 1.0
        
        guard let touch = touches.first else { return }
        let touchLocation = touch.location(in: self)
        
        if contains(touchLocation) {
            action?()
        }
    }
    
    override func contains(_ point: CGPoint) -> Bool {
        let halfWidth = size.width / 2
        let halfHeight = size.height / 2
        let margin: CGFloat = 10.0

        let expandedBounds = CGRect(x: -halfWidth - margin,
                                    y: -halfHeight - margin,
                                    width: size.width + margin * 2,
                                    height: size.height + margin * 2)
        return expandedBounds.contains(point)
    }
}
