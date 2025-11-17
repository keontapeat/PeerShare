import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var authManager: AuthManager
    @State private var username = ""
    @State private var password = ""
    @State private var isSignUp = false
    @State private var showForgotPassword = false
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Dynamic gradient background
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
                    // Logo with 3D Rotation Animation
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
                    
                    // App Title
                    VStack(spacing: 8) {
                        Text("PeerShare")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(themeManager.background)
                        
                        Text("Welcome back!")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(themeManager.background.opacity(0.8))
                    }
                    
                    // Input Fields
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
                    
                    // Sign In Button
                    Button(action: login) {
                        HStack {
                            if authManager.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: themeManager.background))
                                    .scaleEffect(0.8)
                            } else {
                                Text("Sign In")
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
                    .disabled(username.isEmpty || password.isEmpty || authManager.isLoading)
                    .padding(.horizontal)
                    .scaleEffect(authManager.isLoading ? 0.95 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: authManager.isLoading)
                    
                    if let error = authManager.error {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .padding(.horizontal)
                    }
                    
                    // Footer Options
                    HStack {
                        Button("Forgot Password?") {
                            showForgotPassword = true
                        }
                        .foregroundColor(themeManager.background)
                        .font(.system(size: 14, weight: .medium))
                        
                        Spacer()
                        
                        Button("Create Account") {
                            isSignUp = true
                        }
                        .foregroundColor(themeManager.background)
                        .font(.system(size: 14, weight: .medium))
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationDestination(isPresented: $isSignUp) {
                SignUpView()
            }
            .sheet(isPresented: $showForgotPassword) {
                ForgotPasswordView()
            }
        }
    }
    
    private func login() {
        Task {
            do {
                try await authManager.signIn(username: username, password: password)
            } catch {
                print("Login error: \(error)")
            }
        }
    }
}

#if DEBUG
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            LoginView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .previewDisplayName("Light Mode")
            
            LoginView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
#endif