//
//  StreamingEventDecoder.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//

import SwiftUI

class StreamingEventDecoder {
    enum MessageError: Error {
        case decodingFailed
        case invalidJSON
        case invalidFormat
        case unknownEventType
    }
    
    /// Decodes a LiveAvatar FULL-mode event arriving on the `agent-response`
    /// LiveKit topic. Every event carries `event_id` / `event_type` /
    /// `session_id`; command-specific fields sit alongside them.
    func decodeMessage(_ data: Data) throws -> StreamingEvent {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let eventType = json["event_type"] as? String else {
            throw MessageError.invalidJSON
        }

        // `avatar.speak_started` / `speak_ended` reference the task they belong
        // to; fall back to the envelope id when no task is attached.
        let taskId = (json["task"] as? [String: Any])?["id"] as? String
            ?? json["event_id"] as? String
            ?? UUID().uuidString

        switch eventType {
        case "avatar.speak_started":
            return AvatarStartTalkingEvent(taskId: taskId)

        case "avatar.speak_ended":
            return AvatarStopTalkingEvent(taskId: taskId)

        // Transcripts stream word-by-word as `.chunk`, then land once more in
        // full on the un-suffixed event.
        case "avatar.transcription.chunk":
            guard let message = json["text"] as? String else {
                throw MessageError.invalidFormat
            }
            return AvatarTalkingMessageEvent(message: message, isFinal: false)

        case "avatar.transcription":
            guard let message = json["text"] as? String else {
                throw MessageError.invalidFormat
            }
            return AvatarTalkingMessageEvent(message: message, isFinal: true)

        case "user.transcription.chunk":
            guard let message = json["text"] as? String else {
                throw MessageError.invalidFormat
            }
            return UserTalkingMessageEvent(message: message, isFinal: false)

        case "user.transcription":
            guard let message = json["text"] as? String else {
                throw MessageError.invalidFormat
            }
            return UserTalkingMessageEvent(message: message, isFinal: true)

        case "user.started_speaking":
            return UserStartTalkingEvent()

        case "user.stopped_speaking":
            return UserStopTalkingEvent()

        case "session.stopped":
            return SessionStoppedEvent(reason: json["end_reason"] as? String)

        case "session.state_updated":
            return SessionStateUpdatedEvent(state: json["state"] as? String)

        default:
            throw MessageError.unknownEventType
        }
    }
}


protocol StreamingEvent {
    var type: String { get }
}

struct AvatarStartTalkingEvent: StreamingEvent {
    let type = "avatar.speak_started"
    let taskId: String
}

struct AvatarStopTalkingEvent: StreamingEvent {
    let type = "avatar.speak_ended"
    let taskId: String
}

struct AvatarTalkingMessageEvent: StreamingEvent {
    let type = "avatar.transcription"
    let message: String
    /// `true` when `message` is the whole utterance rather than a chunk.
    let isFinal: Bool
}

struct UserTalkingMessageEvent: StreamingEvent {
    let type = "user.transcription"
    let message: String
    let isFinal: Bool
}

struct UserStartTalkingEvent: StreamingEvent {
    let type = "user.started_speaking"
}

struct UserStopTalkingEvent: StreamingEvent {
    let type = "user.stopped_speaking"
}

struct SessionStoppedEvent: StreamingEvent {
    let type = "session.stopped"
    let reason: String?
}

struct SessionStateUpdatedEvent: StreamingEvent {
    let type = "session.state_updated"
    let state: String?
}
