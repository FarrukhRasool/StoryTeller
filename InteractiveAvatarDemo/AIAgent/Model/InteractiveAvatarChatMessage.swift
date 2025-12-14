//
//  InteractiveAvatarChatMessage.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//
import SwiftUI
import Foundation

struct InteractiveAvatarChatMessage: Hashable, Equatable {
    let id: UUID
    let isUserMessage: Bool
    let message: String
}
