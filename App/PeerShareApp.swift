import SwiftUI

@main
struct PeerShareApp: App {
    // Initialize the StateObject with the shared instance
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var authManager = AuthManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(themeManager)
                .environmentObject(authManager)
                .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
                .animation(.easeInOut(duration: 0.3), value: themeManager.isDarkMode)
        }
    }
}