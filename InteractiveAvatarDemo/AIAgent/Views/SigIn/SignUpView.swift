import SwiftUI

struct StoryCategory: Identifiable, Hashable {
    let id = UUID()
    let name: String
}

struct SignUpView: View {
    @EnvironmentObject var router: Router
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var age = 5
    @State private var gender = "Male"
    @State private var username = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedCategories: [StoryCategory] = []
    @State private var showCategoriesPicker = false
    @State private var isSigningUp = false
    
    // Toast state
    @State private var showToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .success
    
    @Environment(\.dismiss) private var dismiss
    
    private let genders = ["Male", "Female", "Non-binary", "Prefer not to say"]
    private let categories: [StoryCategory] = [
        StoryCategory(name: "Horror"),
        StoryCategory(name: "Religious"),
        StoryCategory(name: "Sci-fi"),
        StoryCategory(name: "Adventure"),
        StoryCategory(name: "Fairy Tale"),
        StoryCategory(name: "Mystery"),
        StoryCategory(name: "Friendship"),
        StoryCategory(name: "Historical")
    ]
    private let ageRange = Array(5...16)
    
    var body: some View {
        ZStack {
            // MARK: - Background
            AppTheme.Colors.backgroundPrimary
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 28) {
                    Text("Create Account")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.Colors.textPrimary)

                    // MARK: - Form
                    VStack(spacing: 16) {

                        themedTextField(title: "First Name", text: $firstName)
                            .textInputAutocapitalization(.words)

                        themedTextField(title: "Last Name", text: $lastName)
                            .textInputAutocapitalization(.words)

                        themedPicker {
                            Picker("Age", selection: $age) {
                                ForEach(ageRange, id: \.self) {
                                    Text("\($0)").tag($0)
                                }
                            }
                        }

                        themedPicker {
                            Picker("Gender", selection: $gender) {
                                ForEach(genders, id: \.self) { gender in
                                    Text(gender)
                                }
                            }
                        }

                        themedTextField(title: "Username", text: $username)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)

                        themedSecureField(title: "Password", text: $password)
                        themedSecureField(title: "Confirm Password", text: $confirmPassword)

                        // MARK: - Categories
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Story Categories")
                                .font(.caption)
                                .foregroundColor(AppTheme.Colors.textSecondary)

                            Button {
                                showCategoriesPicker.toggle()
                            } label: {
                                if selectedCategories.isEmpty {
                                    emptyCategoryView
                                } else {
                                    selectedCategoryView
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 32)

                    // MARK: - Sign Up Button
                    Button(action: signUp) {
                        Group {
                            if isSigningUp {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Sign Up")
                                    .font(.headline)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(.white)
                    }
                    .background(AppTheme.Gradients.primary)
                    .cornerRadius(14)
                    .padding(.horizontal, 32)
                    .disabled(isSigningUp)

                    Spacer(minLength: 32)
                }
            }
            
            // MARK: - Toast Overlay
            if showToast {
                VStack {
                    Spacer()
                    ToastView(message: toastMessage, type: toastType)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.easeInOut, value: showToast)
                        .padding(.bottom, 24)
                }
            }
        }
        .sheet(isPresented: $showCategoriesPicker) {
            NavigationStack {
                List(categories, id: \.id) { category in
                    MultipleSelectionRow(
                        category: category,
                        isSelected: selectedCategories.contains(category)
                    ) {
                        if selectedCategories.contains(category) {
                            selectedCategories.removeAll { $0 == category }
                        } else {
                            selectedCategories.append(category)
                        }
                    }
                }
                .navigationTitle("Select Categories")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showCategoriesPicker = false }
                    }
                }
            }
        }
    }
    
    // MARK: - Toast Helper
    private func showToastMessage(_ message: String, type: ToastType) {
        toastMessage = message
        toastType = type
        
        withAnimation {
            showToast = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                showToast = false
            }
        }
    }
    
    // MARK: - SignUp Logic
    private func signUp() {
        isSigningUp = true
        
        // Validation
        guard !firstName.trimmingCharacters(in: .whitespaces).isEmpty else {
            showToastMessage("First Name is required.", type: .error)
            isSigningUp = false
            return
        }
        guard !lastName.trimmingCharacters(in: .whitespaces).isEmpty else {
            showToastMessage("Last Name is required.", type: .error)
            isSigningUp = false
            return
        }
        guard ageRange.contains(age) else {
            showToastMessage("Please select a valid age.", type: .error)
            isSigningUp = false
            return
        }
        guard !gender.isEmpty else {
            showToastMessage("Please select a gender.", type: .error)
            isSigningUp = false
            return
        }
        guard !username.trimmingCharacters(in: .whitespaces).isEmpty else {
            showToastMessage("Username is required.", type: .error)
            isSigningUp = false
            return
        }
        guard !password.isEmpty && !confirmPassword.isEmpty else {
            showToastMessage("Password and confirmation are required.", type: .error)
            isSigningUp = false
            return
        }
        guard password == confirmPassword else {
            showToastMessage("Passwords do not match.", type: .error)
            isSigningUp = false
            return
        }
        guard !selectedCategories.isEmpty else {
            showToastMessage("Please select at least one story category.", type: .error)
            isSigningUp = false
            return
        }
        
        Streaming.signUp(
            username: username,
            displayName: "\(firstName) \(lastName)",
            age: age,
            password: password,
            favoriteThemes: selectedCategories.map { $0.name }.joined(separator: ", ")
        ) { result in
            isSigningUp = false
            switch result {
            case .success(let response):
                print("🎉 User created: \(response.username)")
                showToastMessage("Account created successfully!", type: .success)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    dismiss()
                }
            case .failure(let error):
                print("⚠️ Signup failed: \(error.localizedDescription)")
                showToastMessage("Signup failed. Please try again.", type: .error)
            }
        }
    }
    
    @ViewBuilder
    private func themedPicker<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .pickerStyle(.menu)
            .padding()
            .frame(maxWidth: .infinity)
            .background(AppTheme.Colors.surface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.Colors.divider, lineWidth: 1)
            )
            .foregroundColor(AppTheme.Colors.textPrimary)
    }

    private var emptyCategoryView: some View {
        Text("Select Categories")
            .foregroundColor(AppTheme.Colors.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(AppTheme.Colors.surface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.Colors.divider, lineWidth: 1)
            )
    }

    private var selectedCategoryView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(selectedCategories) { category in
                    Text(category.name)
                        .font(.caption)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(AppTheme.Colors.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    AppTheme.Colors.accentSecondary.opacity(0.35),
                                    lineWidth: 0.8
                                )
                        )
                        .cornerRadius(16)
                }
            }
            .padding(8)
            .background(AppTheme.Colors.surface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.Colors.divider, lineWidth: 1)
            )
        }
    }
}

private struct MultipleSelectionRow: View {
    let category: StoryCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack {
                Text(category.name)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.green)
                }
            }
        }
        .foregroundColor(.primary)
    }
}

#Preview {
    SignUpView()
        .environmentObject(Router())
}
