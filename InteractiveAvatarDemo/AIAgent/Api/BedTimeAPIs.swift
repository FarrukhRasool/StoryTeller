//
//  BedTimeAPIs.swift
//  InteractiveAvatarDemo
//
//  Created by Farrukh on 18/12/2025.
//

import Foundation
import Alamofire

extension Streaming  {
    static func generateResponse(text: String, conversationId: Int? = nil, completion: @escaping (Result<StoryCreateResponse, Error>) -> Void) {
        let url = "http://localhost:8000/stories/create"
        let request = StoryRequest(prompt: text, conversationId: conversationId)
        guard let token = LoggedInUser.shared.accessToken
        else { return }
        
        let headers: HTTPHeaders = [
            "Authorization": "Bearer \(token)",
            "Accept": "application/json",
            "Content-Type": "application/json"
        ]
    
        var params: [String: Any] = [
            "prompt": text
        ]

        if let conversationId {
            params["conversationId"] = conversationId
        }
        
        AF.request(
            url,
            method: .post,
            parameters: params,
            encoding: JSONEncoding.default,   // ✅ correct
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

    static func signIn(
        username: String,
        password: String,
        completion: @escaping (Result<SignInResponse, Error>) -> Void) {
            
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
    
    static func getMessages(conversationId: Int ,completion: @escaping (Result<[MessageResponse], Error>) -> Void) {
        let url = "http://localhost:8000/conversations/\(conversationId)/messages"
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
        .responseDecodable(of: [MessageResponse].self) { response in
            switch response.result {
            case .success(let conversations):
                print("✅ Found \(conversations.count) conversations")
                for conv in conversations {
                    print("   - ID: \(conv.id), Title: \(conv.content), Messages: \(conv.role)")
                }
                completion(.success(conversations))
                
            case .failure(let error):
                print("❌ Failed to list conversations: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
    }
    
    static func deleteConversation(conversationId: Int ,completion: @escaping (Result<DeleteResponse, Error>) -> Void) {
        let url = "http://localhost:8000/conversations/\(conversationId)"
        guard let token = LoggedInUser.shared.accessToken else {
            return
        }
        let headers: HTTPHeaders = [
            "Authorization": "Bearer \(token)",
            "Accept": "application/json"
        ]
        
        AF.request(
            url,
            method: .delete,
            headers: headers
        )
        .validate()
        .responseDecodable(of: DeleteResponse.self) { response in
            switch response.result {
            case .success(let response):
                print("✅ Found \(response.status)")
                print("Messages: \(response.message)")
                
                completion(.success(response))
                
            case .failure(let error):
                print("❌ Failed to list conversations: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
    }
}



struct StoryRequest: Codable {
    let prompt: String
    let conversationId: Int?
    
    enum CodingKeys: String, CodingKey {
        case prompt
        case conversationId = "conversation_id"
    }
}

struct StoryCreateResponse: Codable {
    let status: String
    let conversationId: Int
    let title: String
    let story: String
    let model: String
    let storysource: String
    let intentDecisionSource: String
    let usegutenbergTool: Bool?
    let decisionReason: String
    
    
//    let response: String
    init(status: String, conversationId: Int, title: String, story: String, model: String, storysource: String, intentDecisionSource: String) {
        self.status = status
        self.conversationId = conversationId
        self.title = title
        self.story = story
        self.model = model
        self.storysource = storysource
        self.intentDecisionSource = intentDecisionSource
        self.usegutenbergTool = false
        self.decisionReason = ""
    }
    private enum CodingKeys: String, CodingKey {
        case status
        case conversationId = "conversation_id"
        case title
        case story
        case model
        case storysource = "story_source"
        case intentDecisionSource = "intent_decision_source"
        
        case decisionReason = "decision_reason"
        case usegutenbergTool = "useGutenbergTool"
    }
}

struct Conversation: Decodable, Identifiable, Hashable {
    let id: Int
    let user_id: Int
    let title: String?
    let story_source: String?
    let created_at: String
    let updated_at: String
    let message_count: Int
}

struct MessageResponse: Codable {
    let id: Int
    let role: String
    let content: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case role
        case content
        case createdAt = "created_at"
    }
}

struct DeleteResponse: Codable {
    let status: String
    let message: String
}
