//  Created for MirageQuestofLuck in 2025
//  SKPhysycsContact+extension.swift
//

import SpriteKit

extension SKPhysicsContact {
   var masks: Set<UInt32> {
      [bodyA.categoryBitMask, bodyB.categoryBitMask]
   }
   
   var nodes: (SKSpriteNode, SKSpriteNode)? {
      guard let nodeA = bodyA.node as? SKSpriteNode,
            let nodeB = bodyB.node as? SKSpriteNode else { return nil }
      return (nodeA, nodeB)
   }
   
   func nodes(matching first: UInt32, _ second: UInt32) -> (SKSpriteNode, SKSpriteNode)? {
      guard masks == [first, second],
            let (nodeA, nodeB) = nodes else { return nil }
      
      if bodyA.categoryBitMask == first {
         return (nodeA, nodeB)
      } else {
         return (nodeB, nodeA)
      }
   }
}

