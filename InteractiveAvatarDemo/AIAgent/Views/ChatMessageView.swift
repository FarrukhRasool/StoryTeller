//
//  ChatMessageView.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//

import SwiftUI

struct ChatMessageView: View {
    let chatMessage: InteractiveAvatarChatMessage
    var body: some View {
        HStack(alignment: .top) {
            if chatMessage.isUserMessage {
                Spacer() // Pushes user message to the right
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(alignment: .top, spacing: 8) {
                        Text(chatMessage.message)
                            .foregroundStyle(Color.white)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: 18)
                            .padding(8)
                            .background {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.accentColor.opacity(0.6))
                            }
                    }
                }
            } else {
                HStack(alignment: .top, spacing: 8) {
                    Image("ic_user_1")
                        .resizable()
                        .frame(width: 18, height: 18)
                        .padding(.vertical, 5)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(chatMessage.message)
                            .foregroundStyle(Color.white)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: 18)
                            .padding(8)
                    }.background {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.accentColor.opacity(0.25))
                    }
                    
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity)
        
    }
}

#Preview {
    ChatMessageView(chatMessage: InteractiveAvatarChatMessage(id: UUID(), isUserMessage: true, message: ""))
}
