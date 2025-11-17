import SwiftUI
import Combine

// MARK: - Enhanced Feed View with All New Features
struct EnhancedFeedView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var authManager: AuthManager
    @StateObject private var viewModel = EnhancedFeedViewModel()
    
    @State private var showingVibeCheck = false
    @State private var showingFlexPoints = false
    @State private var showingAuraScore = false
    @State private var showingCircles = false
    @State private var showingChallenges = false
    @State private var currentVibe: VibeType = .hype
    @State private var selectedFeedFilter: FeedFilter = .all
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                LazyVStack(spacing: 12) {
                    // Vibe Check Banner (Sticky at top)
                    vibeCheckBanner
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    
                    // Unique Features Quick Access
                    uniqueFeaturesBar
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    
                    // Feed Filter Tabs
                    feedFilterTabs
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    
                    // Stories Section (Enhanced)
                    EnhancedStoriesSection(stories: viewModel.stories)
                        .padding(.top, 8)
                    
                    // Create Post Prompt
                    EnhancedCreatePostPrompt()
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    
                    // Enhanced Feed Posts
                    ForEach(viewModel.filteredPosts) { post in
                        EnhancedPostCard(post: post)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                            .onAppear {
                                if post.id == viewModel.filteredPosts.last?.id {
                                    viewModel.loadMorePosts()
                                }
                            }
                    }
                    
                    // Loading Indicator
                    if viewModel.isLoading {
                        ProgressView()
                            .scaleEffect(1.2)
                            .padding(.vertical, 20)
                    }
                    
                    // Bottom Padding
                    Color.clear
                        .frame(height: 100)
                }
                .padding(.top, 1)
            }
            .refreshable {
                await viewModel.refreshFeed()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingVibeCheck) {
            VibeCheckView()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showingFlexPoints) {
            FlexPointsView()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showingAuraScore) {
            AuraScoreView()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showingCircles) {
            CirclesView()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showingChallenges) {
            ChallengesView()
                .environmentObject(themeManager)
        }
    }
    
    // MARK: - Vibe Check Banner
    private var vibeCheckBanner: some View {
        Button(action: { showingVibeCheck = true }) {
            HStack(spacing: 12) {
                // Animated Vibe Emoji
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: currentVibe.gradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Text(String(currentVibe.rawValue.prefix(2)))
                        .font(.system(size: 24))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Vibe: \(currentVibe.rawValue.dropFirst(2))")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                    
                    Text("Tap to change your vibe")
                        .font(.system(size: 13))
                        .foregroundColor(themeManager.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(themeManager.secondaryText)
            }
            .padding(16)
            .background(themeManager.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Unique Features Bar
    private var uniqueFeaturesBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // Flex Points
                FeatureButton(
                    icon: "⚡️",
                    title: "Flex Points",
                    value: "2.4K",
                    color: .purple
                ) {
                    showingFlexPoints = true
                }
                
                // Aura Score
                FeatureButton(
                    icon: "✨",
                    title: "Aura",
                    value: "847",
                    color: .pink
                ) {
                    showingAuraScore = true
                }
                
                // Circles
                FeatureButton(
                    icon: "👥",
                    title: "Circles",
                    value: "5",
                    color: .blue
                ) {
                    showingCircles = true
                }
                
                // Challenges
                FeatureButton(
                    icon: "🏆",
                    title: "Challenges",
                    value: "3",
                    color: .orange
                ) {
                    showingChallenges = true
                }
                
                // Ghost Mode Toggle
                GhostModeButton()
            }
            .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Feed Filter Tabs
    private var feedFilterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(FeedFilter.allCases, id: \.self) { filter in
                    FilterTab(
                        filter: filter,
                        isSelected: selectedFeedFilter == filter
                    ) {
                        withAnimation(.spring()) {
                            selectedFeedFilter = filter
                            viewModel.filterFeed(by: filter)
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

// MARK: - Feed Filter
enum FeedFilter: String, CaseIterable {
    case all = "All"
    case following = "Following"
    case circles = "Circles"
    case vibeMatch = "Vibe Match"
    case trending = "Trending"
    case challenges = "Challenges"
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .following: return "person.2"
        case .circles: return "circle.hexagongrid"
        case .vibeMatch: return "waveform.path.ecg"
        case .trending: return "flame"
        case .challenges: return "trophy"
        }
    }
}

// MARK: - Feature Button
struct FeatureButton: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(icon)
                    .font(.system(size: 20))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text(value)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(color)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Ghost Mode Button
struct GhostModeButton: View {
    @State private var isGhostMode = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring()) {
                isGhostMode.toggle()
            }
        }) {
            HStack(spacing: 8) {
                Text("👻")
                    .font(.system(size: 20))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ghost Mode")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text(isGhostMode ? "ON" : "OFF")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(isGhostMode ? .purple : .gray)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isGhostMode ? Color.purple.opacity(0.1) : Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isGhostMode ? Color.purple : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Filter Tab
struct FilterTab: View {
    let filter: FeedFilter
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: filter.icon)
                    .font(.system(size: 14, weight: .medium))
                
                Text(filter.rawValue)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isSelected ?
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                ) :
                LinearGradient(colors: [Color(.systemGray6)], startPoint: .top, endPoint: .bottom)
            )
            .clipShape(Capsule())
            .shadow(color: isSelected ? .blue.opacity(0.3) : .clear, radius: 8, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Enhanced Create Post Prompt
struct EnhancedCreatePostPrompt: View {
    @State private var showingCreatePost = false
    @State private var showingPostTypeSelector = false
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: { showingCreatePost = true }) {
                HStack(spacing: 12) {
                    Image("user-profile-image")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("What's your vibe today?")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text("Share photos, videos, polls & more...")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                    
                    Spacer()
                }
                .padding(16)
                .background(themeManager.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(PlainButtonStyle())
            
            // Quick Create Buttons
            HStack(spacing: 0) {
                QuickCreateButton(icon: "photo.fill", title: "Photo", color: .green)
                Divider().frame(height: 30)
                QuickCreateButton(icon: "video.fill", title: "Video", color: .blue)
                Divider().frame(height: 30)
                QuickCreateButton(icon: "chart.bar.fill", title: "Poll", color: .orange)
                Divider().frame(height: 30)
                QuickCreateButton(icon: "music.note", title: "Music", color: .pink)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(themeManager.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 2)
    }
}

struct QuickCreateButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Enhanced Stories Section
struct EnhancedStoriesSection: View {
    let stories: [Story]
    @State private var selectedStory: Story?
    @State private var showingCreateStory = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Stories")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { showingCreateStory = true }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Add")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(stories) { story in
                        Button(action: { selectedStory = story }) {
                            StoryView(story: story)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        .padding(.horizontal, 16)
    }
}

// MARK: - Enhanced Feed ViewModel
@MainActor
class EnhancedFeedViewModel: ObservableObject {
    @Published var posts: [EnhancedFeedPost] = []
    @Published var filteredPosts: [EnhancedFeedPost] = []
    @Published var stories: [Story] = Story.sampleStories
    @Published var isLoading = false
    @Published var currentFilter: FeedFilter = .all
    
    init() {
        loadPosts()
    }
    
    func loadPosts() {
        posts = EnhancedFeedPost.mockPosts
        filteredPosts = posts
    }
    
    func refreshFeed() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Shuffle for demo
        posts.shuffle()
        filterFeed(by: currentFilter)
        stories.shuffle()
        
        isLoading = false
    }
    
    func loadMorePosts() {
        let morePosts = EnhancedFeedPost.mockPosts.shuffled().prefix(3)
        posts.append(contentsOf: morePosts)
        filterFeed(by: currentFilter)
    }
    
    func filterFeed(by filter: FeedFilter) {
        currentFilter = filter
        
        switch filter {
        case .all:
            filteredPosts = posts
        case .following:
            filteredPosts = posts // In real app, filter by following
        case .circles:
            filteredPosts = posts // In real app, filter by circles
        case .vibeMatch:
            filteredPosts = posts // In real app, filter by vibe
        case .trending:
            filteredPosts = posts.sorted { $0.totalReactions > $1.totalReactions }
        case .challenges:
            filteredPosts = posts // In real app, filter challenge posts
        }
    }
}

// MARK: - Placeholder Views
struct CirclesView: View {
    var body: some View {
        NavigationView {
            Text("Circles Feature - Coming Soon")
                .navigationTitle("Circles")
        }
    }
}

struct ChallengesView: View {
    var body: some View {
        NavigationView {
            Text("Challenges Feature - Coming Soon")
                .navigationTitle("Challenges")
        }
    }
}

// MARK: - Preview
#if DEBUG
struct EnhancedFeedView_Previews: PreviewProvider {
    static var previews: some View {
        EnhancedFeedView()
            .environmentObject(ThemeManager.shared)
            .environmentObject(AuthManager.shared)
    }
}
#endif

