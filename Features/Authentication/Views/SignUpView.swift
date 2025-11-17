import SwiftUI

struct SignUpView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        themeManager.primary.opacity(0.8),
                        themeManager.primary.opacity(0.6),
                        themeManager.secondary.opacity(0.4)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    ZStack {
                        Circle()
                            .fill(themeManager.background.opacity(0.3))
                            .frame(width: 200, height: 200)
                        
                        Image("PeerShare 1")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                            .foregroundColor(themeManager.background)
                    }
                    .shadow(color: themeManager.shadow, radius: 10, x: 0, y: 5)
                    .rotation3DEffect(
                        .degrees(rotationAngle),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .onAppear {
                        withAnimation(Animation.linear(duration: 5).repeatForever(autoreverses: false)) {
                            rotationAngle = 360
                        }
                    }
                    
                    VStack(spacing: 8) {
                        Text("PeerShare")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(themeManager.background)
                        
                        Text("Join the community!")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(themeManager.background.opacity(0.8))
                    }
                    
                    VStack(spacing: 16) {
                        TextField("Username", text: $username)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                            .padding()
                            .background(themeManager.background.opacity(0.9))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(themeManager.border.opacity(0.3), lineWidth: 1)
                            )
                        
                        TextField("Email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                            .padding()
                            .background(themeManager.background.opacity(0.9))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(themeManager.border.opacity(0.3), lineWidth: 1)
                            )
                            
                        SecureField("Password", text: $password)
                            .textFieldStyle(.roundedBorder)
                            .padding()
                            .background(themeManager.background.opacity(0.9))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(themeManager.border.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal)
                    
                    Button(action: signUp) {
                        HStack {
                            if authManager.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: themeManager.background))
                                    .scaleEffect(0.8)
                            } else {
                                Text("Create Account")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                        }
                        .foregroundColor(themeManager.background)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    themeManager.primary.opacity(0.8),
                                    themeManager.primary
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .shadow(color: themeManager.shadow, radius: 5, x: 0, y: 3)
                    }
                    .disabled(username.isEmpty || email.isEmpty || password.isEmpty || authManager.isLoading)
                    .padding(.horizontal)
                    .scaleEffect(authManager.isLoading ? 0.95 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: authManager.isLoading)
                    
                    if let error = authManager.error {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .padding(.horizontal)
                    }
                    
                    HStack {
                        Button("Already have an account?") {
                            dismiss()
                        }
                        .foregroundColor(themeManager.background)
                        .font(.system(size: 14, weight: .medium))
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(themeManager.background)
                    }
                }
            }
        }
    }
    
    private func signUp() {
        Task {
            do {
                let _ = try await authManager.signUp(username: username, email: email, password: password)
                dismiss()
            } catch {
                print("Sign up error: \(error)")
            }
        }
    }
}

#if DEBUG
struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            SignUpView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .previewDisplayName("Light Mode")
            
            SignUpView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
#endif