import SwiftUI

struct HomeLandingView: View  {
    @EnvironmentObject var router: Router

    var body: some View {
        ZStack {
            // Background
            AppTheme.Colors.backgroundPrimary
                .ignoresSafeArea()

            VStack(spacing: 32) {

                Spacer(minLength: 40)

                VStack(spacing: 16) {
                    Text("Welcome to Bedtime Stories!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text("Relax, listen, and enjoy magical stories crafted for children ages 5 to 15.")
                        .font(.title3)
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()

                Button {
                    let avatar = avatarModel()
                    router.navigate(to: .avatar(conversationId: nil))
                } label: {
                    Text("Start")
                        .font(.headline)
                        .frame(width: 180, height: 48)
                        .background(AppTheme.Gradients.primary)
                        .cornerRadius(14)
                        .foregroundColor(.white)
                }

                Spacer(minLength: 40)
            }
            .padding()
        }
        .onAppear {
            Streaming.listConversations { result in
                switch result {
                case .success(let conversations):
                    print("User has \(conversations.count) conversations")
                    
                case .failure(let error):
                    print("Error fetching conversations: \(error.localizedDescription)")
                }
            }
        }
    }

    func avatarModel() -> InteractiveAvatarPreview {
        .santa
    }
}



#Preview {
    HomeLandingView().environmentObject(Router())
}
