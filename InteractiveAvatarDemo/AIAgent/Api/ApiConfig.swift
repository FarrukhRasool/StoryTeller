//
//  ApiConfig.swift
//  InteractiveAvatarDemo
//
//  Created by Hwan Moon Lee on 3/25/25.
//

import Foundation

struct ApiConfig {
    static let baseUrl: String = "https://api.heygen.com"
    static let streamingWebSocketBaseUrl: String = "wss://api.heygen.com/v1/ws/streaming.chat"
    static let apiKey: String = "MTgwODE3ZjBlN2E2NDJiYTk0M2M0YTI4ZWVlYzE1YTYtMTc1MjUwOTAzMQ=="
}

extension ApiConfig {
    static func streamingWebSocketUrl(sessionId: String, sessionToken: String) -> URL? {
        URL(string: "\(streamingWebSocketBaseUrl)?session_id=\(sessionId)&session_token=\(sessionToken)&audio_transport=livekit&arch_version=v2&silence_response=false&stt_language=en")
    }
}
