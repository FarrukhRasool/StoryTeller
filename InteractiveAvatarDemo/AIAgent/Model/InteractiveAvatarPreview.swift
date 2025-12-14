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
