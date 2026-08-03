//
//  InteractiveAvatarDemoApp.swift
//  InteractiveAvatarDemo
//
//  Created by Hwan Moon Lee on 3/18/25.
//

import SwiftUI

@main
struct InteractiveAvatarDemoApp: App {
    
    @StateObject private var router = Router()
    @StateObject private var session = SessionManager()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                if session.isAuthenticated {
                    listView
                } else {
                    SignInView()
                        .environmentObject(router)
                        .onReceive(NotificationCenter.default.publisher(for: .userDidSignIn)) { _ in
                            session.isAuthenticated = true
                        }
                }
            }
        }
    }
    
    var listView: some View {
        NavigationStack(path: $router.path) {
            ConversationListView()
                .environmentObject(router)
                .environmentObject(session)
        }
        .navigationDestination(for: Router.Destination.self) { route in
            switch route {
            case .signIn:
                SignInView()
                    .environmentObject(router)
                    .onReceive(NotificationCenter.default.publisher(for: .userDidSignIn)) { _ in
                        session.isAuthenticated = true
                    }
            case .avatar(conversationId: let id):
                let avatarModel = avatarModel()
                InteractiveAvatarView(preview: avatarModel, conservationId: id)
                    .environmentObject(router)
            case .conversationDetailView(let conversation):
                ConversationDetailView(conversation: conversation)
                    .environmentObject(router)
            }
        }
    }
    
    func avatarModel() -> InteractiveAvatarPreview {
        .santa
    }
}


extension Notification.Name {
    static let userDidSignIn = Notification.Name("userDidSignIn")
    static let userDidSignOut = Notification.Name("userDidSignOut")
}

class Router: ObservableObject {
    @Published var path: [Router.Destination] = []
    
    func navigate(to route: Router.Destination) {
        path.append(route)
    }
    
    func navigateToRoot() {
        path.removeLast(path.count)
    }
    
    func navigateBack(_ count: Int = 1) {
        path.removeLast(min(count, path.count))
    }
    
    
}


extension Router {
    enum Destination: Hashable {
        case avatar(conversationId: Int?)
        case signIn
        case conversationDetailView(Conversation)
    }
}


