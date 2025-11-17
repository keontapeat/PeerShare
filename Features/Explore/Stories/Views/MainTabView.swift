import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var authManager: AuthManager
    @State private var selectedTab = 0
    @State private var showingCreatePost = false
    @State private var showingNotifications = false
    @State private var tabBarOpacity = 1.0
    @State private var bounceScale = 1.0
    @Namespace private var tabNamespace
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    themeManager.background,
                    themeManager.background.opacity(0.95)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom PeerShare Header
                customPeerShareHeader
                
                // Tab Content
                tabContent
                
                // Custom Tab Bar
                customTabBar
            }
        }
        .sheet(isPresented: $showingCreatePost) {
            CreatePostView()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showingNotifications) {
            NotificationView()
        }
    }
    
    // MARK: - Custom PeerShare Header
    private var customPeerShareHeader: some View {
        HStack {
            // PeerShare Logo and Branding
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [themeManager.primary, themeManager.primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .shadow(color: themeManager.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Image("PeerShare 1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 45, height: 45)
                }
                .rotationEffect(.degrees(showingCreatePost ? 15 : 0))
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showingCreatePost)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("PeerShare")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(themeManager.text)
                    
                    Text(getCurrentTabTitle())
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(themeManager.primary)
                }
            }
            
            Spacer()
            
            // Header Actions
            HStack(spacing: 12) {
                // Create Post Button
                Button(action: {
                    showingCreatePost = true
                    let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                    impactFeedback.impactOccurred()
                }) {
                    ZStack {
                        Circle()
                            .fill(themeManager.primary)
                            .frame(width: 40, height: 40)
                            .shadow(color: themeManager.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                        
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(showingCreatePost ? 0.9 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: showingCreatePost)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Notifications Button
                Button(action: {
                    showingNotifications = true
                    let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                    impactFeedback.impactOccurred()
                }) {
                    ZStack {
                        Circle()
                            .fill(themeManager.cardBackground)
                            .frame(width: 40, height: 40)
                            .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
                        
                        Image(systemName: "bell")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(themeManager.primary)
                        
                        // Notification badge
                        Circle()
                            .fill(Color.red)
                            .frame(width: 12, height: 12)
                            .overlay(
                                Text("3")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 14, y: -14)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                .scaleEffect(showingNotifications ? 0.9 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: showingNotifications)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 50)
        .padding(.bottom, 16)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(themeManager.cardBackground)
                .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 4)
    }
    
    // MARK: - Tab Content
    private var tabContent: some View {
        TabView(selection: $selectedTab) {
            // Feed Tab
            FeedView()
                .environmentObject(themeManager)
                .tag(0)
            
            // Explore Tab
            ExploreView()
                .environmentObject(themeManager)
                .tag(1)
            
            // Activity Tab
            ActivityView()
                .environmentObject(themeManager)
                .tag(2)
            
            // Messaging Tab
            MessagingView()
                .environmentObject(themeManager)
                .tag(3)
            
            // Profile Tab
            ProfileView()
                .environmentObject(themeManager)
                .tag(4)
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .animation(.easeInOut(duration: 0.3), value: selectedTab)
        .onChange(of: selectedTab) { oldValue, newValue in
            // Bounce animation when tab changes
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                bounceScale = 0.95
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    bounceScale = 1.0
                }
            }
            
            // Haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
        .scaleEffect(bounceScale)
        .padding(.top, 8)
    }
    
    // MARK: - Custom Tab Bar
    private var customTabBar: some View {
        HStack {
            // Home Tab
            CustomTabButton(
                icon: "house",
                selectedIcon: "house.fill",
                title: "Home",
                isSelected: selectedTab == 0,
                action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = 0
                    }
                }
            )
            
            // Explore Tab
            CustomTabButton(
                icon: "safari",
                selectedIcon: "safari.fill",
                title: "Explore",
                isSelected: selectedTab == 1,
                action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = 1
                    }
                }
            )
            
            // Center Create Button - PROPERLY CENTERED
            Button(action: {
                showingCreatePost = true
                let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
                impactFeedback.impactOccurred()
            }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [themeManager.primary, themeManager.primary.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                        .shadow(color: themeManager.primary.opacity(0.4), radius: 12, x: 0, y: 6)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                .scaleEffect(showingCreatePost ? 0.9 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: showingCreatePost)
            }
            .buttonStyle(PlainButtonStyle())
            .frame(maxWidth: .infinity)
            
            // Activity Tab
            CustomTabButton(
                icon: "heart",
                selectedIcon: "heart.fill",
                title: "Activity",
                isSelected: selectedTab == 2,
                badge: 3,
                action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = 2
                    }
                }
            )
            
            // Messages Tab
            CustomTabButton(
                icon: "message",
                selectedIcon: "message.fill",
                title: "Messages",
                isSelected: selectedTab == 3,
                badge: 2,
                action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = 3
                    }
                }
            )
            
            // Profile Tab
            CustomTabButton(
                icon: "person.circle",
                selectedIcon: "person.circle.fill",
                title: "Profile",
                isSelected: selectedTab == 4,
                action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = 4
                    }
                }
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(themeManager.cardBackground)
                .shadow(color: themeManager.shadow, radius: 12, x: 0, y: -4)
        )
        .padding(.horizontal, 4)
        .padding(.bottom, 4)
    }
    
    // MARK: - Helper Methods
    private func getCurrentTabTitle() -> String {
        switch selectedTab {
        case 0: return "Your feed"
        case 1: return "Discover content"
        case 2: return "Activity & updates"
        case 3: return "Messages"
        case 4: return "Your profile"
        default: return "Welcome"
        }
    }
}

// MARK: - Custom Tab Button
struct CustomTabButton: View {
    let icon: String
    let selectedIcon: String
    let title: String
    let isSelected: Bool
    let badge: Int?
    let action: () -> Void
    
    @EnvironmentObject private var themeManager: ThemeManager
    
    init(icon: String, selectedIcon: String, title: String, isSelected: Bool, badge: Int? = nil, action: @escaping () -> Void) {
        self.icon = icon
        self.selectedIcon = selectedIcon
        self.title = title
        self.isSelected = isSelected
        self.badge = badge
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    // Tab icon
                    Image(systemName: isSelected ? selectedIcon : icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(isSelected ? themeManager.primary : themeManager.secondaryText)
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
                    
                    // Badge
                    if let badge = badge, badge > 0 {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 18, height: 18)
                            .overlay(
                                Text("\(badge)")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 12, y: -12)
                    }
                }
                
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isSelected ? themeManager.primary : themeManager.secondaryText)
                
                // Active indicator
                if isSelected {
                    Circle()
                        .fill(themeManager.primary)
                        .frame(width: 4, height: 4)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSelected)
    }
}

// MARK: - Supporting Views
struct NotificationView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Notifications")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(themeManager.text)
                        
                        Text("3 new notifications")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(themeManager.secondaryText)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(themeManager.secondaryText)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 40)
                
                // Notifications List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(0..<10) { index in
                            NotificationRow(index: index)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer()
            }
            .background(
                LinearGradient(
                    colors: [themeManager.background, themeManager.background.opacity(0.95)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationBarHidden(true)
        }
    }
}

struct NotificationRow: View {
    let index: Int
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(themeManager.primary.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 20))
                        .foregroundColor(themeManager.primary)
                )
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text("John Doe liked your post")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(themeManager.text)
                
                Text("2 minutes ago")
                    .font(.system(size: 12))
                    .foregroundColor(themeManager.secondaryText)
            }
            
            Spacer()
            
            // PeerShare branding
            VStack(spacing: 2) {
                Image("PeerShare 1")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                
                Text("PS")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(themeManager.primary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(themeManager.cardBackground)
                .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
        )
    }
}

#if DEBUG
struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            MainTabView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .previewDisplayName("Light Mode")
            
            MainTabView()
                .environmentObject(ThemeManager.shared)
                .environmentObject(AuthManager.shared)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
#endif
