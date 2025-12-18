//
//  InteractiveAvatarPreview.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//
import Foundation

struct InteractiveAvatarPreview: Codable, Hashable, Identifiable {
    let quality: String
    let avatarId: String
    let previewImg: String
    let needRemoveBackground: Bool
    let knowledgeBaseId: String
    let shareCode: String?
    let username: String
    var voiceId: String?
    var source: String?
    var avatarName: String
    var isLocal: Bool = false
    
    var previewImageUrl: URL? {
        URL(string: previewImg)
    }
    
    var id: String {
        avatarId
    }
    
    func hash(into hasher: inout Hasher) {
            hasher.combine(avatarId) // or a unique identifier
        }

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.avatarId == rhs.avatarId
    }
}

extension InteractiveAvatarPreview {
    func streamingSessionParam() -> Streaming.SessionParam {
        return  Streaming.SessionParam(avatarName: avatarId,
                                       shareCode: shareCode,
                                       knowledgeBaseId: knowledgeBaseId,
                                       voice: Streaming.SessionParam.Voice(voiceId: voiceId),
                                       source: source ?? "share")
    }
}


struct Conversation: Decodable, Identifiable, Hashable {
    let id: Int
    let user_id: Int
    let title: String?
    let created_at: String
    let updated_at: String
    let message_count: Int
}
