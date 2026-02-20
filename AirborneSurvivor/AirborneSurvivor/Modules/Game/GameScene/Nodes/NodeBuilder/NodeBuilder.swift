//NodeBuilder.swift

import UIKit

//MARK: - NodeBuilderProtocol
protocol NodeBuilderProtocol {
    var gameArea: CGRect { get }
    var size: CGSize { get }
}

//MARK: - NodeBuilder
class NodeBuilder: NodeBuilderProtocol {
    var gameArea: CGRect {
        UIScreen.main.bounds
    }
    
    var size: CGSize {
        CGSize(width: 375, height: 812)
    }
}
