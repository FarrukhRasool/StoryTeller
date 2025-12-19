//
//  ConversationRowView.swift
//  InteractiveAvatarDemo
//
//  Created by Farrukh on 18/12/2025.
//

import SwiftUI

struct ConversationRowView: View {
    let conversation: Conversation
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Circle with first letter of title or "C"
            ZStack {
                Circle()
                    .fill(AppTheme.Colors.accentPrimary.opacity(0.2))
                    .frame(width: 48, height: 48)
                Text(initialLetter)
                    .font(.headline)
                    .foregroundColor(AppTheme.Colors.accentPrimary)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(conversation.title ?? "Untitled Story")
                    .font(.headline)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .lineLimit(2)
                Text("Source : \(conversation.story_source ?? "AI")")
                    .font(.caption)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                HStack {
                    Text("\(conversation.message_count) messages")
                        .font(.caption)
                        .foregroundColor(AppTheme.Colors.textSecondary)
                    Spacer()
                    Text(dateFormatted(conversation.updated_at))
                        .font(.caption2)
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(AppTheme.Colors.surface)
        .cornerRadius(14)
        .shadow(color: AppTheme.Colors.shadow.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var initialLetter: String {
        if let title = conversation.title, !title.isEmpty {
            return String(title.prefix(1))
        }
        return "C"
    }
    
    private func dateFormatted(_ isoString: String) -> String {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: isoString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .short
            displayFormatter.timeStyle = .short
            return displayFormatter.string(from: date)
        }
        return ""
    }
}

#Preview {
    ConversationRowView(conversation: Conversation(id: 0, user_id: 0, title: "King Albert", story_source: nil, created_at: "12-12-2025", updated_at: "Today", message_count: 10))
}
