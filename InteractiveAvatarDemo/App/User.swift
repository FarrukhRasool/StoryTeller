import Foundation
import SwiftUI

final class LoggedInUser {

    static let shared = LoggedInUser()

    private init() {
//        loadFromDisk()
        logout()
    }

    // MARK: - Storage

    private let userDefaultsKey = "authUserData"
    private var data: SignInResponse?

    // MARK: - Public Accessors

    var accessToken: String? {
        data?.accessToken
    }

    var isLoggedIn: Bool {
        data != nil
    }

    // MARK: - Public API

    func setUser(_ authData: SignInResponse) {
        data = authData
        persist(authData)
    }

    func logout() {
        data = nil
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }

    // MARK: - Persistence

    private func persist(_ data: SignInResponse) {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
    }

    private func loadFromDisk() {
        guard
            let stored = UserDefaults.standard.data(forKey: userDefaultsKey),
            let decoded = try? JSONDecoder().decode(SignInResponse.self, from: stored)
        else { return }

        data = decoded
    }

    // MARK: - Network

    func refreshFromServer() {
        let demoUser = "test_730395"
        let demoPassword = "mystory123"

        Streaming.signIn(username: demoUser, password: demoPassword) { [weak self] result in
            switch result {
            case .success(let response):
                self?.setUser(response)
                print("✅ User refreshed: \(response.username)")

            case .failure(let error):
                print("⚠️ Failed to refresh user: \(error.localizedDescription)")
            }
        }
    }
}


struct SignInResponse: Codable {
    let accessToken: String
    let tokenType: String
    let userId: Int
    let username: String
    let displayName: String
    
    private enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case userId = "user_id"
        case username
        case displayName = "display_name"
    }
}

struct SignInRequest: Encodable {
    let username: String
    let password: String 
}


struct SignUpResponse: Decodable {
    let username: String
    let displayName: String
    let age: Int

    enum CodingKeys: String, CodingKey {
        case username
        case displayName = "display_name"
        case age
    }
}
