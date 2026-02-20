//  Created for AirborneSurvivor in 2025
//  PopupKind.swift
//

import SwiftUI

enum PopupKind: Equatable {
    case info
    case confirm
    case pause
    case gameOver
}

enum PopupResult: Equatable {
    case ok
    case confirm
    case cancel
    case `return`
    case restart
    case exit
}

enum PopupButtonStyleKind: Equatable {
    case primary
    case secondary
    case destructive
}

struct PopupButton: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let result: PopupResult
    let style: PopupButtonStyleKind
}

// MARK: - Конфиг
struct PopupConfig: Equatable {
    let kind: PopupKind
    let message: String?
    let messageColor: Color?
    let score: Int?
    let buttons: [PopupButton]
    let icon: Image?    

    // INFO: title + message + [OK]
    static func info(
        message: String,
        okTitle: String = "OK",
        icon: Image? = nil
    ) -> Self {
        .init(
            kind: .info,
            message: message,
            messageColor: .white,
            score: nil,
            buttons: [
                .init(title: okTitle, result: .ok, style: .primary)
            ],
            icon: icon
        )
    }

    // CONFIRM: title + message + [Cancel, Confirm]
    static func confirm(
        message: String,
        confirmTitle: String = "CONFIRM",
        cancelTitle: String = "CANCEL",
        icon: Image? = nil
    ) -> Self {
        .init(
            kind: .confirm,
            message: message,
            messageColor: .white,
            score: nil,
            buttons: [
                .init(title: confirmTitle, result: .confirm, style: .primary),
                .init(title: cancelTitle, result: .cancel, style: .secondary)
            ],
            icon: icon
        )
    }

    // PAUSE: [Return, Restart, Exit]
    static func pause(
        returnTitle: String = "RETURN",
        restartTitle: String = "RESTART",
        exitTitle: String = "EXIT",
        icon: Image? = nil
    ) -> Self {
        .init(
            kind: .pause,
            message: nil,
            messageColor: nil,
            score: nil,
            buttons: [
                .init(title: returnTitle,  result: .return,  style: .primary),
                .init(title: restartTitle, result: .restart, style: .secondary),
                .init(title: exitTitle,    result: .exit,    style: .destructive)
            ],
            icon: icon
        )
    }

    // GAME OVER: message + score + [Restart, Exit]
    static func gameOver(
        message: String?,
        messageColor: Color? = .customOrange,
        score: Int,
        restartTitle: String = "RESTART",
        exitTitle: String = "EXIT",
        icon: Image? = Image(.icCoin)
    ) -> Self {
        .init(
            kind: .gameOver,
            message: message,
            messageColor: messageColor,
            score: score,
            buttons: [
                .init(title: restartTitle, result: .restart, style: .primary),
                .init(title: exitTitle,    result: .exit,    style: .secondary)
            ],
            icon: icon
        )
    }
}
