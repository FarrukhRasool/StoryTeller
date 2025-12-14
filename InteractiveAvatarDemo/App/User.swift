import Foundation
import SwiftUI

@MainActor
final class LoggedInUser {

    static let shared = LoggedInUser()

    private init() {
        loadFromDisk()
    }

    // MARK: - Storage

    private let userDefaultsKey = "authUserData"
    private(set) var data: SignInResponse?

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
        else {
            return
        }

        data = decoded
    }

    // MARK: - Network (Explicit Call)

    func refreshFromServer() {
        let demoUser = "test_730395"
        let demoPassword = "mystory123"

        Streaming.signIn(username: demoUser, password: demoPassword) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }

                switch result {
                case .success(let response):
                    self.setUser(response)
                    print("✅ User refreshed: \(response.username)")

                case .failure(let error):
                    print("⚠️ Failed to refresh user: \(error.localizedDescription)")
                }
            }
        }
    }
}
