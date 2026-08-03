//
//  Streaming.swift
//  InteractiveAvatarDemo
//
//  Created by Hwan Moon Lee on 3/18/25.
//

import Foundation
import Alamofire

struct Streaming {
    /// Result of `POST /v1/sessions/token`. The token authenticates the
    /// subsequent `sessions/start` call and nothing else.
    struct SessionToken: Codable {
        let sessionId: String
        let sessionToken: String
    }

    /// Result of `POST /v1/sessions/start` — the LiveKit room to join.
    struct Session: Codable {
        let sessionId: String
        let livekitUrl: String
        let livekitClientToken: String
        let livekitAgentToken: String?
        let maxSessionDuration: Int?
        let wsUrl: String?
    }

    struct SessionParam: RequestParamsProtocol {
        struct AvatarPersona: RequestParamsProtocol {
            let contextId: String
            var voiceId: String?
            var language: String = "en"
        }

        let avatarId: String
        var avatarPersona: AvatarPersona
        var mode: String = "FULL"
        var isSandbox: Bool = false
        var interactivityType: String = "CONVERSATIONAL"
    }
}

struct ApiGenericDataResponse<T: Codable>: Codable {
    let data: T?
}

struct ApiDataResponse<T: Codable>: Codable {
    let code: Int
    let data: T?
    let msg: String?
    let message: String?
}

struct ApiResponse: Codable {
    let code: Int
    let msg: String?
    let message: String?
}

//struct GenerateApiResponse: Codable {
//    let response: String
//}

struct GenerateApiResponse: Codable {
    let response: String
    let documents: [Document]
     
    init(response: String, documents: [Document]) {
        self.response = response
        self.documents = documents
    }
    
    struct Document: Codable {
        let name, mainPrice: String
        let status: String
        let id: String
        let createdAt: String

        enum CodingKeys: String, CodingKey {
            case name
            case mainPrice = "main_price"
            case status, id
            case createdAt = "created_at"
        }
    }
}





extension Streaming {

    static func createSessionToken(param: SessionParam) -> ApiRequest<ApiDataResponse<SessionToken>> {
        ApiRequest(
            endpoint: "/v1/sessions/token",
            method: .post,
            parameters: param.asDictionary(),
            auth: .apiKey
        )
    }

    /// Starts the session the token was minted for. Takes no body — the
    /// avatar, persona and mode are all baked into the token.
    static func start(sessionToken: String) -> ApiRequest<ApiDataResponse<Session>> {
        ApiRequest(
            endpoint: "/v1/sessions/start",
            method: .post,
            auth: .bearer(sessionToken)
        )
    }

    static func stop(sessionId: String) -> ApiRequest<ApiResponse> {
        ApiRequest(
            endpoint: "/v1/sessions/stop",
            method: .post,
            parameters: ["session_id": sessionId, "reason": "USER_CLOSED"],
            auth: .apiKey
        )
    }

    static func keepAlive(sessionId: String) -> ApiRequest<ApiResponse> {
        ApiRequest(
            endpoint: "/v1/sessions/keep-alive",
            method: .post,
            parameters: ["session_id": sessionId],
            auth: .apiKey
        )
    }
}



