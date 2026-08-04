//
//  ApiConfig.swift
//  InteractiveAvatarDemo
//
//  Created by Hwan Moon Lee on 3/25/25.
//

import Foundation

struct ApiConfig {
    static let baseUrl: String = "https://api.liveavatar.com"
    static let apiKey: String = Secrets.liveAvatarApiKey

    /// Context the avatar runs with. Stories are pushed verbatim via
    /// `avatar.speak_text`, so this only shapes the opening line and any
    /// off-script replies.
    /// Contexts are per-account, so this must be re-created if the API key
    /// changes — a stale ID fails token creation with "Context not found".
    static let contextId: String = "cd8febd2-eac0-4f0e-85b6-1bac5bf1c184"

    /// LiveKit data-channel topics used by LiveAvatar FULL mode.
    /// Commands go out on `agentControl`, events come back on `agentResponse`.
    static let agentControlTopic: String = "agent-control"
    static let agentResponseTopic: String = "agent-response"

    /// Sessions are capped at `max_session_duration` (120s at time of writing)
    /// unless kept alive. Ping comfortably inside that window.
    static let keepAliveInterval: TimeInterval = 45
}
