//
//  Streaming.swift
//  InteractiveAvatarDemo
//
//  Created by Hwan Moon Lee on 3/18/25.
//

import Foundation
import Alamofire

struct Streaming {
    struct Session: Codable {
        let sessionId: String
        let sdp: String?
        let accessToken: String
        let url: String
        let isPaid: Bool
        let sessionDurationLimit: Int
        let realtimeEndpoint: String
    }
    
    struct SessionParam: RequestParamsProtocol {
        struct Voice: RequestParamsProtocol {
            var voiceId: String?
        }
        
        let avatarName: String
        let shareCode: String?
        let knowledgeBaseId: String
        var voice: Voice?
        var version: String = "v2"
        var waitList: Bool = false
        var videoEncoding: String = "H264"
        var quality: String = "high"
        var source: String = "share"
        var language: String = "en"
        var iaIsLivekitTransport: Bool = true
    }
    
    struct StreamingToken: Codable {
        let token: String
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

struct StoryCreateResponse: Codable {
//    let status: String
//    let conversationId: Int
//    let title: String
//    let story: String
//    let model: String
    let response: String
    // CodingKeys map Swift camelCase to server snake_case
    private enum CodingKeys: String, CodingKey {
//        case status
//        case conversationId = "conversation_id"
//        case title
//        case story
//        case model
        case response
    }
}



extension Streaming {
    
    static func new(param: SessionParam) -> ApiRequest<ApiDataResponse<Session>> {
        ApiRequest(
            endpoint: "/v1/realtime.new",
            method: .post,
            parameters: param.asDictionary()
        )
    }
    
    static func createToken(sessionId: String) -> ApiRequest<ApiGenericDataResponse<StreamingToken>> {
        ApiRequest(
            endpoint: "/v1/streaming.create_token",
            method: .post,
            parameters: ["session_id": sessionId, "paid": true]
        )
    }
    
    static func start(sessionId: String) -> ApiRequest<ApiResponse> {
        ApiRequest(
            endpoint: "/v1/realtime.start",
            method: .post,
            parameters: ["session_id": sessionId]
        )
    }
    
    
    
    static func stop(sessionId: String) -> ApiRequest<ApiResponse> {
        ApiRequest(
            endpoint: "/v1/realtime.stop",
            method: .post,
            parameters: ["session_id": sessionId]
        )
    }
    
    static func task(sessionId: String, accessToken: String, text: String, isRepeat: Bool) -> ApiRequest<ApiResponse> {
        ApiRequest(
            endpoint: "/v1/streaming.task",
            method: .post,
            parameters: ["session_id": sessionId, "text": text, "task_type": "repeat"]
        )
    }
    
    
    
    
//    static func generateResponse(text: String, completion: @escaping (Result<StoryCreateResponse, Error>) -> Void) {
//           let url = "http://localhost:8000/stories/create"
//
//           guard let token = LoggedInUser.shared.accessToken
//           else { return }
//                let headers: HTTPHeaders = [
//                    "Authorization": "Bearer \(token)",
//                    "Accept": "application/json",
//                    "Content-Type": "application/json"
//                ]
//        
//                let parameters: [String: String] = [
//                    "prompt": text
//                ]
//        
//                AF.request(
//                    url,
//                    method: .post,
//                    parameters: parameters,
//                    encoder: JSONParameterEncoder.default,
//                    headers: headers
//                )
//                .validate()
//                .responseDecodable(of: StoryCreateResponse.self) { response in
//                    switch response.result {
//                    case .success(let data):
//                                completion(.success(data))
//                    case .failure(let error):
//                                completion(.failure(error))
//                    }
//                }
//        }
    
    static func generateResponse(text: String, completion: @escaping (Result<StoryCreateResponse, Error>) -> Void) {
            let url = "http://localhost:8000/mcp/query"
            guard let token = LoggedInUser.shared.accessToken
            else { return }

                let headers: HTTPHeaders = [
                    "Authorization": "Bearer \(token)",
                    "Accept": "application/json",
                    "Content-Type": "application/json"
                ]
        
                let parameters: [String: String] = [
                    "query": text
                ]
        
                AF.request(
                    url,
                    method: .post,
                    parameters: parameters,
                    encoder: JSONParameterEncoder.default,
                    headers: headers
                )
                .validate()
                .responseDecodable(of: StoryCreateResponse.self) { response in
                    switch response.result {
                    case .success(let data):
                                completion(.success(data))
                    case .failure(let error):
                                completion(.failure(error))
                    }
                }
        }
    
    
    static func generateResponseAudio(wavData: Data, completion: @escaping (Result<String, Error>) -> Void) {
            let url = "https://backend.todopharma.com/api/agents/generate-response/"
            
        let token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3NTEwNjA5MDIsImlzcyI6IkFQSUplMjZaamg4YUFYRCIsIm5iZiI6MTc1MDk3NDUwMiwic3ViIjoiY2xpZW50IiwidmlkZW8iOnsiY2FuUHVibGlzaCI6dHJ1ZSwiY2FuUHVibGlzaERhdGEiOnRydWUsImNhblN1YnNjcmliZSI6dHJ1ZSwiY2FuVXBkYXRlT3duTWV0YWRhdGEiOmZhbHNlLCJyb29tIjoiNDZjNGU2OTEtNTJkNy0xMWYwLWFlMTEtNDJlYjBiYjQ1Y2RiIiwicm9vbUpvaW4iOnRydWV9fQ.Hhm32ZgCCsAU6nuBF1hAxzvHMfBy1ePbTaSZH-jD4gQ"
            let headers: HTTPHeaders = [
                "Authorization": "Bearer \(token)",
                "Accept": "*/*"
            ]
            
            AF.upload(
                multipartFormData: { formData in
                    formData.append(Data(AvatarConfig.shared.category.utf8), withName: "domain")
                    formData.append(Data(AvatarConfig.shared.language.utf8), withName: "lang")
                    formData.append(wavData, withName: "audio_file", fileName: "recording.wav", mimeType: "audio/wav")
                },
                to: url,
                method: .post,
                headers: headers
            )
            .validate()
            .responseDecodable(of: GenerateApiResponse.self) { response in
                switch response.result {
                case .success(let data):
                    completion(.success(data.response))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    
    
    
    static func generateResponseVideo(mp4Data: Data,
                                      completion: @escaping (Result<ProcessVideoAPIResponse, Error>) -> Void) {
        
        let url = "https://backend.todopharma.com/api/agents/process-video/"
        let token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3NTEwNjA5MDIsImlzcyI6IkFQSUplMjZaamg4YUFYRCIsIm5iZiI6MTc1MDk3NDUwMiwic3ViIjoiY2xpZW50IiwidmlkZW8iOnsiY2FuUHVibGlzaCI6dHJ1ZSwiY2FuUHVibGlzaERhdGEiOnRydWUsImNhblN1YnNjcmliZSI6dHJ1ZSwiY2FuVXBkYXRlT3duTWV0YWRhdGEiOmZhbHNlLCJyb29tIjoiNDZjNGU2OTEtNTJkNy0xMWYwLWFlMTEtNDJlYjBiYjQ1Y2RiIiwicm9vbUpvaW4iOnRydWV9fQ.Hhm32ZgCCsAU6nuBF1hAxzvHMfBy1ePbTaSZH-jD4gQ"
            let headers: HTTPHeaders = [
                "Authorization": "Bearer \(token)",
                "Accept": "*/*"
            ]
        
        AF.upload(
            multipartFormData: { formData in
                formData.append(Data(AvatarConfig.shared.category.utf8), withName: "domain")
                formData.append(Data(AvatarConfig.shared.language.utf8), withName: "lang")
                formData.append(mp4Data, withName: "video_file", fileName: "video_file.mp4", mimeType: "video/mp4")
            },
            to: url,
            method: .post,
            headers: headers
        )
        .validate()
        .responseDecodable(of: ProcessVideoAPIResponse.self) { response in
            switch response.result {
            case .success(let data):
                completion(.success(data))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    static func getActiveSubscription(completion: @escaping (Result<ActiveSubscription, Error>) -> Void) {
            
            let url = "https://backend.todopharma.com/api/payments/active-subscription"
            
         let token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3NTEwNjA5MDIsImlzcyI6IkFQSUplMjZaamg4YUFYRCIsIm5iZiI6MTc1MDk3NDUwMiwic3ViIjoiY2xpZW50IiwidmlkZW8iOnsiY2FuUHVibGlzaCI6dHJ1ZSwiY2FuUHVibGlzaERhdGEiOnRydWUsImNhblN1YnNjcmliZSI6dHJ1ZSwiY2FuVXBkYXRlT3duTWV0YWRhdGEiOmZhbHNlLCJyb29tIjoiNDZjNGU2OTEtNTJkNy0xMWYwLWFlMTEtNDJlYjBiYjQ1Y2RiIiwicm9vbUpvaW4iOnRydWV9fQ.Hhm32ZgCCsAU6nuBF1hAxzvHMfBy1ePbTaSZH-jD4gQ"
            let headers: HTTPHeaders = [
                "Authorization": "Bearer \(token)",
                "Accept": "*/*"
            ]
            
            AF.request(url, method: .get, headers: headers)
                .validate()
                .responseDecodable(of: ActiveSubscription.self) { response in
                    switch response.result {
                    case .success(let subscription):
                        completion(.success(subscription))
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
        }

    
    
   


    static func signIn(username: String, password: String, completion: @escaping (Result<SignInResponse, Error>) -> Void) {
            
            let signInURL = "http://localhost:8000/auth/signin"
            let parameters: [String: String] = [
                "username": username,
                "password": password
            ]
        
            let headers: HTTPHeaders = [
                "Content-Type": "application/x-www-form-urlencoded",
                "Accept": "application/json"
            ]
            
            AF.request(
                signInURL,
                method: .post,
                parameters: parameters,
                encoding: URLEncoding.default,
                headers: headers
            )
            .validate()
            .responseDecodable(of: SignInResponse.self) { response in
                switch response.result {
                case .success(let authData):
                    print("Sign-in successful for user: \(authData.username)")
                    completion(.success(authData))
                    
                case .failure(let error):
                    print("Sign-in failed with error: \(error.localizedDescription)")
                    completion(.failure(error))
                }
            }
        }
    
    
    static func signUp(
            username: String,
            displayName: String,
            age: Int,
            password: String,
            favoriteThemes: String,
            completion: @escaping (Result<SignUpResponse, Error>) -> Void
        ) {

            let signUpURL = "http://localhost:8000/auth/signup"

            let parameters: [String: Any] = [
                "username": username,
                "display_name": displayName,
                "age": age,
                "password": password,
                "favorite_themes": favoriteThemes
            ]

            let headers: HTTPHeaders = [
                "Content-Type": "application/json",
                "Accept": "application/json"
            ]

            AF.request(
                signUpURL,
                method: .post,
                parameters: parameters,
                encoding: JSONEncoding.default,
                headers: headers
            )
            .validate(statusCode: 200..<300)
            .responseDecodable(of: SignUpResponse.self) { response in
                switch response.result {
                case .success(let signUpData):
                    print("✅ Sign-up successful for user: \(signUpData.username)")
                    completion(.success(signUpData))

                case .failure(let error):
                    print("❌ Sign-up failed: \(error.localizedDescription)")
                    completion(.failure(error))
                }
            }
        }

        static func listConversations(completion: @escaping (Result<[Conversation], Error>) -> Void) {
            let url = "http://localhost:8000/conversations"
            guard let token = LoggedInUser.shared.accessToken else {
                return
            }
            let headers: HTTPHeaders = [
                "Authorization": "Bearer \(token)",
                "Accept": "application/json"
            ]
            
            AF.request(
                url,
                method: .get,
                headers: headers
            )
            .validate()
            .responseDecodable(of: [Conversation].self) { response in
                switch response.result {
                case .success(let conversations):
                    print("✅ Found \(conversations.count) conversations")
                    for conv in conversations {
                        print("   - ID: \(conv.id), Title: \(conv.title), Messages: \(conv.message_count)")
                    }
                    completion(.success(conversations))
                    
                case .failure(let error):
                    print("❌ Failed to list conversations: \(error.localizedDescription)")
                    completion(.failure(error))
                }
            }
        }


}

struct ActiveSubscription: Codable {
    let plan: String

    enum CodingKeys: String, CodingKey {
        case plan = "plan_name"
    }
}

struct Conversation: Decodable, Identifiable {
    let id: Int
    let user_id: Int
    let title: String?
    let created_at: String
    let updated_at: String
    let message_count: Int
}

