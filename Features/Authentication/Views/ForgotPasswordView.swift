import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        NavigationView {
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
                            .frame(width: 180, height: 180)
                        
                        Image("PeerShare 1")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 90, height: 90)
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
                        Text("Reset Password")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(themeManager.background)
                        
                        Text("Enter your email to receive a reset link")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(themeManager.background.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    
                    // Input Field
                    VStack(spacing: 16) {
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
                    }
                    .padding(.horizontal)
                    
                    // Send Reset Link Button
                    Button(action: resetPassword) {
                        HStack {
                            if authManager.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: themeManager.background))
                                    .scaleEffect(0.8)
                            } else {
                                Text("Send Reset Link")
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
                    .disabled(email.isEmpty || authManager.isLoading)
                    .padding(.horizontal)
                    .scaleEffect(authManager.isLoading ? 0.95 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: authManager.isLoading)
                    
                    if let error = authManager.error {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .padding(.horizontal)
                    }
                    
                    Spacer()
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
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(themeManager.background)
                    .font(.system(size: 16, weight: .medium))
                }
            }
        }
    }
    
    private func resetPassword() {
        Task {
            do {
                let _ = try await authManager.resetPassword(email: email)
                dismiss()
            } catch {
                print("Reset password error: \(error)")
            }
        }
    }
}

#if DEBUG
struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ForgotPasswordView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .previewDisplayName("Light Mode")
            
            ForgotPasswordView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
#endif