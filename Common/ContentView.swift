import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var authManager: AuthManager
    @State private var showSplash = true

    var body: some View {
        ZStack {
            // Background
            themeManager.background
                .ignoresSafeArea()
            
            if showSplash {
                SplashScreen()
                    .transition(.opacity)
                    .zIndex(1)
            } else {
                mainContent
                    .transition(.opacity)
                    .zIndex(0)
            }
        }
        .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
        .animation(.easeInOut(duration: 0.5), value: showSplash)
        .onAppear {
            // Auto-bypass login for development 🔥
            authManager.bypassLogin()
            
            // Show splash screen for 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
    
    @ViewBuilder
    private var mainContent: some View {
        if authManager.isAuthenticated {
            MainTabView()
        } else {
            LoginView()
        }
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ContentView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .previewDisplayName("Light Mode")
            
            ContentView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
#endif