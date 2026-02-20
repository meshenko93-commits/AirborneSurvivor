//  Created for MirageQuestofLuck in 2025
//  PhysicsCategory.swift
//

import Foundation

// MARK: - Typealias PC
typealias PC = PhysicsCategory

// MARK: - PhysicsCategory
enum PhysicsCategory {
    static let plane: UInt32  = 0x1 << 1
    static let rocket: UInt32 = 0x1 << 2
    static let drone: UInt32  = 0x1 << 3
}
