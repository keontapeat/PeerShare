import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var authManager: AuthManager
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var viewModel = ProfileViewModel()
    
    @State private var selectedTab: ProfileTab = .posts
    @State private var showingEditProfile = false
    @State private var showingSettings = false
    @State private var showingFollowers = false
    @State private var showingFollowing = false
    @State private var showingStoryHighlights = false
    @State private var profileImageScale: CGFloat = 1.0
    @State private var headerOffset: CGFloat = 0
    @State private var isFollowing = false
    @State private var showingQRCode = false
    @State private var showingCreateHighlight = false
    
    private let hapticFeedback = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        ZStack {
            // Background
            themeManager.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Profile Header with Parallax Effect
                    profileHeaderSection
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onAppear {
                                        headerOffset = geometry.frame(in: .global).minY
                                    }
                                    .onChange(of: geometry.frame(in: .global).minY) { _, newValue in
                                        headerOffset = newValue
                                    }
                            }
                        )
                    
                    // Story Highlights
                    storyHighlightsSection
                        .padding(.top, 20)
                    
                    // Profile Actions
                    profileActionsSection
                        .padding(.top, 20)
                    
                    // Bio Section
                    bioSection
                        .padding(.top, 16)
                    
                    // Content Tabs
                    contentTabsSection
                        .padding(.top, 24)
                    
                    // Content Grid
                    contentGridSection
                        .padding(.top, 16)
                }
                .padding(.horizontal, 16)
            }
            .refreshable {
                await refreshProfile()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingEditProfile) {
            ProfileEditView()
        }
        .sheet(isPresented: $showingSettings) {
            ProfileSettingsView()
        }
        .sheet(isPresented: $showingFollowers) {
            ProfileFollowersView()
        }
        .sheet(isPresented: $showingFollowing) {
            ProfileFollowingView()
        }
        .sheet(isPresented: $showingQRCode) {
            ProfileQRCodeView()
        }
        .fullScreenCover(isPresented: $showingCreateHighlight) {
            ProfileCreateHighlightView()
        }
    }
    
    // MARK: - Profile Header Section
    private var profileHeaderSection: some View {
        VStack(spacing: 0) {
            // Top Navigation Bar
            topNavigationBar
                .padding(.top, 50)
            
            // Profile Info
            HStack(alignment: .top, spacing: 20) {
                // Profile Image with Ring
                profileImageWithRing
                
                // Stats Section
                profileStatsSection
            }
            .padding(.top, 20)
        }
    }
    
    // MARK: - Top Navigation Bar
    private var topNavigationBar: some View {
        HStack {
            // Back Button
            Button(action: {
                // Navigation back
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(themeManager.text)
                    .frame(width: 44, height: 44)
                    .background(themeManager.cardBackground)
                    .clipShape(Circle())
                    .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            // Username
            Text("@sbkeonta_")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(themeManager.text)
            
            Spacer()
            
            // Menu Button
            Menu {
                Button(action: { showingQRCode = true }) {
                    Label("QR Code", systemImage: "qrcode")
                }
                Button(action: { showingSettings = true }) {
                    Label("Settings", systemImage: "gearshape")
                }
                Button(action: { }) {
                    Label("Archive", systemImage: "archivebox")
                }
                Button(action: { }) {
                    Label("Share Profile", systemImage: "square.and.arrow.up")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(themeManager.text)
                    .frame(width: 44, height: 44)
                    .background(themeManager.cardBackground)
                    .clipShape(Circle())
                    .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Profile Image with Ring
    private var profileImageWithRing: some View {
        ZStack {
            // Gradient Ring
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [.purple, .pink, .orange, .yellow],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
                .frame(width: 94, height: 94)
                .shadow(color: .purple.opacity(0.3), radius: 8, x: 0, y: 4)
            
            // Profile Image
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    profileImageScale = 1.1
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        profileImageScale = 1.0
                    }
                }
                
                hapticFeedback.impactOccurred()
            }) {
                Image("user-profile-image")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 88, height: 88)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(themeManager.background, lineWidth: 2)
                    )
            }
            .scaleEffect(profileImageScale)
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Profile Stats Section
    private var profileStatsSection: some View {
        VStack(spacing: 16) {
            // Stats Row
            HStack(spacing: 0) {
                StatItemView(
                    number: "1,234",
                    label: "Posts",
                    action: { }
                )
                
                StatItemView(
                    number: "15.2K",
                    label: "Followers",
                    action: { showingFollowers = true }
                )
                
                StatItemView(
                    number: "892",
                    label: "Following",
                    action: { showingFollowing = true }
                )
            }
            
            // Name and Bio Preview
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Shot By Keonta")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(themeManager.text)
                    
                    // Verified Badge
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                }
                
                Text("📍 Flint, Michigan")
                    .font(.system(size: 14))
                    .foregroundColor(themeManager.secondaryText)
                
                Text("🎬 Videographer & Content Creator")
                    .font(.system(size: 14))
                    .foregroundColor(themeManager.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, 8)
    }
    
    // MARK: - Story Highlights Section
    private var storyHighlightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Story Highlights")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(themeManager.text)
                
                Spacer()
                
                Button(action: { showingStoryHighlights = true }) {
                    Text("See All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(themeManager.primary)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    // Add New Highlight
                    Button(action: { showingCreateHighlight = true }) {
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(themeManager.cardBackground)
                                    .frame(width: 70, height: 70)
                                    .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
                                
                                Image(systemName: "plus")
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundColor(themeManager.primary)
                            }
                            
                            Text("New")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(themeManager.text)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Existing Highlights
                    ForEach(mockHighlights) { highlight in
                        HighlightItemView(highlight: highlight)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    // MARK: - Profile Actions Section
    private var profileActionsSection: some View {
        HStack(spacing: 12) {
            // Edit Profile Button
            Button(action: {
                showingEditProfile = true
                hapticFeedback.impactOccurred()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 16, weight: .medium))
                    
                    Text("Edit Profile")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [themeManager.primary, themeManager.primary.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(25)
                .shadow(color: themeManager.primary.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Share Profile Button
            Button(action: {
                hapticFeedback.impactOccurred()
            }) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(themeManager.primary)
                    .frame(width: 50, height: 50)
                    .background(themeManager.cardBackground)
                    .clipShape(Circle())
                    .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())
            
            // More Options Button
            Button(action: {
                hapticFeedback.impactOccurred()
            }) {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(themeManager.primary)
                    .frame(width: 50, height: 50)
                    .background(themeManager.cardBackground)
                    .clipShape(Circle())
                    .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Bio Section
    private var bioSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Full Bio
            Text("Creating visual stories that inspire and connect 🎬\n💼 Available for collaborations\n🌟 Follow for daily content\n📧 shotbykeonta@gmail.com")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(themeManager.text)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Website Link
            Button(action: {}) {
                HStack(spacing: 8) {
                    Image(systemName: "link")
                        .font(.system(size: 14))
                    
                    Text("shotbykeonta.com")
                        .font(.system(size: 15, weight: .medium))
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 12))
                }
                .foregroundColor(themeManager.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(themeManager.primary.opacity(0.1))
                .cornerRadius(20)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Content Tabs Section
    private var contentTabsSection: some View {
        HStack(spacing: 0) {
            ForEach(ProfileTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = tab
                    }
                    hapticFeedback.impactOccurred()
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(selectedTab == tab ? themeManager.primary : themeManager.secondaryText)
                        
                        Text(tab.rawValue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(selectedTab == tab ? themeManager.primary : themeManager.secondaryText)
                        
                        // Active Indicator
                        Rectangle()
                            .fill(selectedTab == tab ? themeManager.primary : Color.clear)
                            .frame(height: 2)
                            .animation(.easeInOut(duration: 0.2), value: selectedTab)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .background(
            Rectangle()
                .fill(themeManager.border)
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    // MARK: - Content Grid Section
    private var contentGridSection: some View {
        Group {
            switch selectedTab {
            case .textPosts:
                StatusPostView()
                    .environmentObject(themeManager)
            case .posts, .reels, .tagged:
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 3), spacing: 2) {
                    ForEach(0..<24) { index in
                        ContentGridItem(index: index, selectedTab: selectedTab)
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: selectedTab)
    }
    
    // MARK: - Mock Data
    private var mockHighlights: [StoryHighlight] {
        [
            StoryHighlight(id: "1", title: "Travel", coverImage: "friend_post", storyCount: 12),
            StoryHighlight(id: "2", title: "Work", coverImage: "friend_post2", storyCount: 8),
            StoryHighlight(id: "3", title: "Food", coverImage: "friend_post3", storyCount: 15),
            StoryHighlight(id: "4", title: "Friends", coverImage: "friend_profile", storyCount: 6),
            StoryHighlight(id: "5", title: "Events", coverImage: "friend_profile2", storyCount: 10)
        ]
    }
    
    // MARK: - Helper Methods
    private func refreshProfile() async {
        await MainActor.run {
            viewModel.fetchUserPosts()
            viewModel.fetchUserStats()
        }
    }
}

// MARK: - Supporting Views
struct StatItemView: View {
    let number: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(number)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct HighlightItemView: View {
    let highlight: StoryHighlight
    
    var body: some View {
        Button(action: {}) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 70, height: 70)
                    
                    Image(highlight.coverImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 66, height: 66)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 2)
                        )
                }
                
                Text(highlight.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ContentGridItem: View {
    let index: Int
    let selectedTab: ProfileTab
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        Button(action: {}) {
            GeometryReader { geometry in
                ZStack {
                    // Content based on selected tab
                    switch selectedTab {
                    case .posts:
                        Image(getPostImage(for: index))
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: geometry.size.width)
                            .clipped()
                        
                        // Video indicator for some posts
                        if index % 4 == 0 {
                            VStack {
                                HStack {
                                    Spacer()
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white)
                                        .padding(6)
                                        .background(Color.black.opacity(0.6))
                                        .clipShape(Circle())
                                        .padding(8)
                                }
                                Spacer()
                            }
                        }
                        
                    case .reels:
                        Image(getReelImage(for: index))
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: geometry.size.width)
                            .clipped()
                        
                        // Reels indicator
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "play.rectangle.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white)
                                    .padding(6)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                                    .padding(8)
                            }
                            Spacer()
                        }
                        
                    case .tagged:
                        Image(getTaggedImage(for: index))
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: geometry.size.width)
                            .clipped()
                        
                        // Tagged indicator
                        VStack {
                            HStack {
                                Image(systemName: "person.crop.square")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white)
                                    .padding(6)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                                    .padding(8)
                                Spacer()
                            }
                            Spacer()
                        }
                    case .textPosts:
                        Rectangle()
                            .frame(width: geometry.size.width, height: geometry.size.width)
                            .foregroundColor(.red)
                    }
                }
                .background(Color.gray.opacity(0.2))
                .cornerRadius(4)
                .aspectRatio(1, contentMode: .fit)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .aspectRatio(1, contentMode: .fit)
    }
    
    private func getPostImage(for index: Int) -> String {
        let images = ["friend_post", "friend_post2", "friend_post3", "friend_profile", "friend_profile2"]
        return images[index % images.count]
    }
    
    private func getReelImage(for index: Int) -> String {
        let images = ["friend_profile3", "friend_profile4", "friend_profile5", "friend_post"]
        return images[index % images.count]
    }
    
    private func getTaggedImage(for index: Int) -> String {
        let images = ["friend_profile", "friend_profile2", "friend_post2", "friend_post3"]
        return images[index % images.count]
    }
}

// MARK: - Supporting Types
enum ProfileTab: String, CaseIterable {
    case posts = "Posts"
    case textPosts = "Text Posts"
    case reels = "Reels"
    case tagged = "Tagged"
    
    var iconName: String {
        switch self {
        case .posts: return "grid"
        case .textPosts: return "text.bubble"
        case .reels: return "play.rectangle"
        case .tagged: return "person.crop.square"
        }
    }
}

struct StoryHighlight: Identifiable {
    let id: String
    let title: String
    let coverImage: String
    let storyCount: Int
}

// MARK: - Placeholder Sheet Views
struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Edit Profile")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("Profile editing functionality here")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { dismiss() }
                }
            }
        }
    }
}

struct ProfileSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Settings")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("Settings functionality here")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ProfileFollowersView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Followers")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("Followers list here")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Followers")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ProfileFollowingView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Following")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("Following list here")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Following")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ProfileQRCodeView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("QR Code")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("QR Code display here")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("QR Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ProfileCreateHighlightView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Create Highlight")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("Create highlight functionality here")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Create Highlight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") { dismiss() }
                }
            }
        }
    }
}

#if DEBUG
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                ProfileView()
                    .environmentObject(AuthManager.shared)
                    .environmentObject(ThemeManager.shared)
            }
            .previewDisplayName("Light Mode")
            
            NavigationStack {
                ProfileView()
                    .environmentObject(AuthManager.shared)
                    .environmentObject(ThemeManager.shared)
            }
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark Mode")
        }
    }
}
#endif
