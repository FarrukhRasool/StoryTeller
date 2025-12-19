import SwiftUI

struct ConversationDetailView: View {
    let conversation: Conversation
    @StateObject private var viewModel = ConversationDetailViewModel()
    @EnvironmentObject var router: Router
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.Colors.accentPrimary))
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Text(error)
                        .foregroundColor(AppTheme.Colors.accentError)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        viewModel.load(conversationId: conversation.id)
                    }
                }
                .padding()
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(viewModel.messages, id: \.id) { msg in
                            ChatMessageView(chatMessage: msg)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Conversation")
        .navigationBarTitleDisplayMode(.inline)
        .background(AppTheme.Colors.backgroundSecondary.ignoresSafeArea())
        .onAppear {
            viewModel.load(conversationId: conversation.id)
        }
        .overlay(
            VStack {
                Spacer()
                Button {
                    router.navigate(to: .avatar(conversationId: conversation.id))
                } label: {
                    Text("Resume Story")
                        .font(.headline)
                        .frame(width: 280,height: 48)
                        .background(AppTheme.Gradients.primary)
                        .cornerRadius(14)
                        .foregroundColor(.white)
                }
                .padding(.bottom, 0)
            }
            .frame(maxWidth: .infinity)
            , alignment: .bottom
        )
    }
}

final class ConversationDetailViewModel: ObservableObject {
    @Published var messages: [InteractiveAvatarChatMessage] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    func load(conversationId: Int) {
        isLoading = true
        errorMessage = nil
        Streaming.getMessages(conversationId: conversationId) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                switch result {
                case .success(let responses):
                    self.messages = responses.map { resp in
                        InteractiveAvatarChatMessage(
                            id: UUID(),
                            isUserMessage: resp.role.lowercased() == "user",
                            message: resp.content
                        )
                    }
                case .failure(let error):
                    self.errorMessage = "Failed to load messages: \(error.localizedDescription)"
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ConversationDetailView(conversation: Conversation(id: 1, user_id: 1, title: "Sample", story_source: nil, created_at: "", updated_at: "", message_count: 2))
            .environmentObject(Router())
    }
}
