import SwiftUI

class ThemeManager: ObservableObject {
    // Create static shared instance
    static let shared = ThemeManager()
    
    @Published var currentTheme: Theme = .light
    @Published var isDarkMode: Bool = false {
        didSet {
            currentTheme = isDarkMode ? .dark : .light
        }
    }
    
    // Internal initializer for singleton pattern and previews
    internal init() {
        // Set initial theme based on system preference
        if let isDark = UserDefaults.standard.object(forKey: "isDarkMode") as? Bool {
            self.isDarkMode = isDark
            self.currentTheme = isDark ? .dark : .light
        }
    }
    
    enum Theme {
        case light
        case dark
        case system
        
        var primaryColor: Color {
            switch self {
            case .light, .system:
                return .blue
            case .dark:
                return .blue
            }
        }
        
        var secondaryColor: Color {
            switch self {
            case .light, .system:
                return .gray
            case .dark:
                return .gray
            }
        }
        
        var backgroundColor: Color {
            switch self {
            case .light, .system:
                return Color(.systemBackground)
            case .dark:
                return Color(.systemBackground)
            }
        }
        
        var cardBackground: Color {
            switch self {
            case .light, .system:
                return Color(.systemBackground)
            case .dark:
                return Color(.systemBackground)
            }
        }
        
        var textColor: Color {
            switch self {
            case .light, .system:
                return Color(.label)
            case .dark:
                return Color(.label)
            }
        }
        
        var secondaryTextColor: Color {
            switch self {
            case .light, .system:
                return Color(.secondaryLabel)
            case .dark:
                return Color(.secondaryLabel)
            }
        }
        
        var shadowColor: Color {
            switch self {
            case .light, .system:
                return Color.black.opacity(0.1)
            case .dark:
                return Color.white.opacity(0.1)
            }
        }
        
        var borderColor: Color {
            switch self {
            case .light, .system:
                return Color(.separator)
            case .dark:
                return Color(.separator)
            }
        }
    }
    
    // Computed properties for easy access to current theme colors
    var primary: Color { currentTheme.primaryColor }
    var secondary: Color { currentTheme.secondaryColor }
    var background: Color { currentTheme.backgroundColor }
    var cardBackground: Color { currentTheme.cardBackground }
    var text: Color { currentTheme.textColor }
    var secondaryText: Color { currentTheme.secondaryTextColor }
    var shadow: Color { currentTheme.shadowColor }
    var border: Color { currentTheme.borderColor }
    
    // Methods
    func toggleTheme() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isDarkMode.toggle()
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    
    func setTheme(_ theme: Theme) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentTheme = theme
            isDarkMode = theme == .dark
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
}

#if DEBUG
extension ThemeManager {
    static var preview: ThemeManager {
        let manager = ThemeManager()
        return manager
    }
}
#endif