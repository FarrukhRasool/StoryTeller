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
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundPrimary
                    .ignoresSafeArea()
                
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
                        VStack(spacing: 16) {
                            
                            // MARK: - Custom Header
                            HStack {
                                Text("Conversations")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppTheme.Colors.textPrimary)
                                Spacer()
                            }
                            .padding()
                            .background(AppTheme.Colors.accentPrimary.opacity(0.1)) // optional background
                            .cornerRadius(12)
                            .padding(.horizontal)
                            
                            LazyVStack(spacing: 12) {
                                ForEach(conversations) { conversation in
                                    ConversationRowView(conversation: conversation)
                                        .onTapGesture {
                                            router.path.append(.conversationDetail(conversation: conversation))
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Conversations")
            .toolbarBackground(AppTheme.Colors.accentPrimary, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .onAppear(perform: fetchConversations)
        }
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
}


#Preview {
    ConversationListView()
}
