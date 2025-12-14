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
    
    func decodeMessage(_ data: Data) throws -> StreamingEvent {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = json["type"] as? String else {
            throw MessageError.invalidJSON
        }
        switch type {
        case "avatar_start_talking":
            guard let taskId = json["task_id"] as? String else {
                throw MessageError.invalidFormat
            }
            return AvatarStartTalkingEvent(taskId: taskId)
            
        case "avatar_stop_talking":
            guard let taskId = json["task_id"] as? String else {
                throw MessageError.invalidFormat
            }
            return AvatarStopTalkingEvent(taskId: taskId)
            
        case "avatar_talking_message":
            guard let message = json["message"] as? String else {
                throw MessageError.invalidFormat
            }
            return AvatarTalkingMessageEvent(message: message)
            
        case "avatar_end_message":
            return AvatarTalkingEndEvent()
            
        case "user_talking_message":
            guard let message = json["message"] as? String else {
                throw MessageError.invalidFormat
            }
            return UserTalkingMessageEvent(message: message)
            
        case "user_end_message":
            return UserTalkingEndEvent()
            
        case "user_start":
            return UserStartTalkingEvent()
            
        case "user_stop":
            return UserStopTalkingEvent()
            
        default:
            throw MessageError.unknownEventType
        }
    }
}


protocol StreamingEvent {
    var type: String { get }
}

struct AvatarStartTalkingEvent: StreamingEvent {
    let type = "avatar_start_talking"
    let taskId: String
}

struct AvatarStopTalkingEvent: StreamingEvent {
    let type = "avatar_stop_talking"
    let taskId: String
}

struct AvatarTalkingMessageEvent: StreamingEvent {
    let type = "avatar_talking_message"
    let message: String
}

struct AvatarTalkingEndEvent: StreamingEvent {
    let type = "avatar_end_message"
}

struct UserTalkingMessageEvent: StreamingEvent {
    let type = "user_talking_message"
    let message: String
}

struct UserTalkingEndEvent: StreamingEvent {
    let type = "user_end_message"
}

struct UserStartTalkingEvent: StreamingEvent {
    let type = "user_start"
}

struct UserStopTalkingEvent: StreamingEvent {
    let type = "user_stop"
}
