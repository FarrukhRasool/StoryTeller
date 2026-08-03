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
        Streaming.SessionParam(
            avatarId: avatarId,
            avatarPersona: Streaming.SessionParam.AvatarPersona(
                contextId: ApiConfig.contextId,
                voiceId: voiceId
            )
        )
    }

    /// The single Santa preview every entry point uses.
    static let santa = InteractiveAvatarPreview(
        quality: "high",
        avatarId: "1c690fe7-23e0-49f9-bfba-14344450285b",
        previewImg: "https://files2.heygen.ai/avatar/v3/3b4e464bf15f4194b082be0e631354c6_46860/preview_target.webp",
        needRemoveBackground: false,
        knowledgeBaseId: "",
        shareCode: "",
        username: "",
        voiceId: nil,
        source: "app",
        avatarName: "Santa"
    )
}



