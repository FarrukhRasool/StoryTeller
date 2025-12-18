import SwiftUI

struct SignInView: View {
    @EnvironmentObject var router: Router
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var isSigningIn = false
    @State private var errorMessage: String?
    @State private var isSignedIn = false
    @State private var showSignUp = false
    
    var body: some View {
        NavigationStack {
            ZStack {

                // Background
                AppTheme.Colors.backgroundPrimary
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    Image("santa")
                        .resizable()
                        .scaledToFit()       // Maintain aspect ratio
                        .frame(width: 156, height: 156)
                        .padding(.top, 40)

                    // Title
                    Text("Welcome Back!")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(AppTheme.Colors.textPrimary)

                    // Form
                    VStack(spacing: 16) {

                        themedTextField(title: "Username", text: $username)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)

                        themedSecureField(title: "Password", text: $password)
                    }
                    .padding(.horizontal, 32)

                    // Sign In Button
                    Button(action: signIn) {
                        if isSigningIn {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("Sign In")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .background(AppTheme.Gradients.primary)
                    .cornerRadius(14)
                    .padding(.horizontal, 32)
                    .disabled(isSigningIn)

                    // Error
                    if let error = errorMessage {
                        Text(error)
                            .foregroundColor(AppTheme.Colors.accentError)
                            .font(.caption)
                            .padding(.horizontal, 32)
                    }

                    // Sign Up CTA
                    HStack {
                        Text("Don't have an account?")
                            .foregroundColor(AppTheme.Colors.textSecondary)

                        Button("Sign Up") {
                            showSignUp = true
                        }
                        .foregroundColor(AppTheme.Colors.accentSecondary)
                    }

                    Spacer()
                }
            }
            .sheet(isPresented: $showSignUp) {
                SignUpView()
                    .environmentObject(router)
            }

        }
    }


    private func signIn() {
        guard !username.isEmpty && !password.isEmpty else {
            errorMessage = "Please enter username and password."
            return
        }
        isSigningIn = true
        errorMessage = nil
        Streaming.signIn(username: username, password: password) { result in
            DispatchQueue.main.async {
                isSigningIn = false
                switch result {
                case .success(let authData):
                    LoggedInUser.shared.setUser(authData)
                    isSignedIn = true
                    NotificationCenter.default.post(name: .userDidSignIn, object: nil)
                    // Navigation on success can be handled by parent view or router
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

#Preview {
    SignInView()
        .environmentObject(Router())
}
