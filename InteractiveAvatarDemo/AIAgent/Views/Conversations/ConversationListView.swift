//
//  ConversationListView.swift
//  InteractiveAvatarDemo
//
//  Created by Farrukh on 18/12/2025.
//

import SwiftUI

struct ConversationListView: View {
    @State private var conversations: [Conversation] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @EnvironmentObject var router: Router
    @EnvironmentObject var session: SessionManager
    
    var body: some View {
        ZStack {
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.Colors.accentPrimary))
            } else if let errorMessage {
                Text(errorMessage)
                    .foregroundColor(AppTheme.Colors.accentError)
                    .multilineTextAlignment(.center)
                    .padding()
            } else {
                ScrollView {
                    
                    LazyVStack(spacing: 12) {
                        ForEach(conversations) { conversation in
                                ConversationRowView(conversation: conversation)
                                .onTapGesture {
                                    router.navigate(to: .conversationDetailView(conversation))
                                }
                        }
                    }
                    .padding()

                }
            }
            
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        router.navigate(to: .avatar(conversationId: nil))
                    } label: {
                        Image("santa_avatar")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 65, height: 65)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.25), radius: 4)
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 24)
                    }
                }
            }
        .onAppear(perform: fetchConversations)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Conversations")
                    .font(.footnote)
                    .foregroundColor(.white)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    LoggedInUser.shared.logout()
                    router.path = []
                       // clear navigation
                    session.signOut()
                }) {
                    Image(systemName: "power")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .background(AppTheme.Colors.backgroundSecondary)
    }
    
    private func fetchConversations() {
        isLoading = true
        errorMessage = nil
        
        Streaming.listConversations { result in
            isLoading = false
            switch result {
            case .success(let convs):
                conversations = convs
            case .failure(let error):
                errorMessage = "Failed to load conversations: \(error.localizedDescription)"
            }
        }
    }
    
    func avatarModel() -> InteractiveAvatarPreview {
        return InteractiveAvatarPreview(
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


#Preview {
    ConversationListView()
}


@MainActor
final class SessionManager: ObservableObject {
    @Published var isAuthenticated: Bool =
        LoggedInUser.shared.isLoggedIn

    func signIn() {
        isAuthenticated = true
    }

    func signOut() {
        isAuthenticated = false
    }
}
