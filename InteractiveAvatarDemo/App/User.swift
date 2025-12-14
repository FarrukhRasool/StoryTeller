//
//  User.swift
//  InteractiveAvatarDemo
//
//  Created by Farrukh on 14/12/2025.
//
import SwiftUI

@MainActor
final class UserSession: ObservableObject {

    static let shared = UserSession()
    private let key = "logged_in_user"

    @Published private(set) var user: User? {
        didSet { save() }
    }

    private init() {
        load()
    }

    func login(user: User) {
        self.user = user
    }

    func logout() {
        user = nil
    }

    private func save() {
        if let user {
            let data = try? JSONEncoder().encode(user)
            UserDefaults.standard.set(data, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let user = try? JSONDecoder().decode(User.self, from: data)
        else { return }

        self.user = user
    }
}


struct User: Codable, Equatable {
    let id: String
    let name: String
    let email: String
}
