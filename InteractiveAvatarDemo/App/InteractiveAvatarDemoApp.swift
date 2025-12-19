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
        InteractiveAvatarPreview(
            quality: "high",
            avatarId: "Santa_Fireplace_Front_public",
            previewImg: "https://files2.heygen.ai/avatar/v3/3b4e464bf15f4194b082be0e631354c6_46860/preview_target.webp",
            needRemoveBackground: false,
            knowledgeBaseId: "",
            shareCode: "",
            username: "",
            voiceId: "83f8d11946b24588857a491e1841c667",
            source: "app",
            avatarName: "Santa"
        )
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


