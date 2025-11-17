import SwiftUI

struct ExploreView: View {
    @State private var stories = Story.sampleStories
    @StateObject private var viewModel = ExploreViewModel()
    @State private var searchText = ""
    @State private var selectedTab = 0
    @State private var selectedStory: Story?
    @State private var showingCreateStory = false
    @Namespace private var namespace
    @EnvironmentObject private var authManager: AuthManager
    @EnvironmentObject private var themeManager: ThemeManager
    
    let columns = [
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1)
    ]

    var body: some View {
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Modern Search Bar Section
                modernSearchSection
                
                // Main Content
                ScrollView {
                    VStack(spacing: 0) {
                        // Enhanced Stories Section
                        enhancedStoriesSection
                            .padding(.top, 8)
                        
                        // Category Tabs
                        modernCategoryTabs
                            .padding(.top, 20)
                        
                        // Content Grid
                        contentGrid
                            .padding(.top, 16)
                    }
                }
                .refreshable {
                    await refreshContent()
                }
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(item: $selectedStory) { story in
            StoryDetailView(story: story)
        }
        .sheet(isPresented: $showingCreateStory) {
            CreateStoryView()
        }
    }
    
    // MARK: - Modern Search Section
    private var modernSearchSection: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                // Search Bar
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    TextField("Search posts, users, hashtags...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .font(.system(size: 16))
                        .submitLabel(.search)
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                searchText = ""
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemBackground))
                .cornerRadius(25)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(searchText.isEmpty ? Color.clear : Color.blue, lineWidth: 2)
                )
                
                // Enhanced Camera Button
                Button(action: {
                    showingCreateStory = true
                }) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.blue.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                        .shadow(color: .blue.opacity(0.4), radius: 12, x: 0, y: 6)
                        .scaleEffect(1.0)
                }
                .buttonStyle(PlainButtonStyle())
                .scaleEffect(showingCreateStory ? 0.95 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: showingCreateStory)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [Color(.systemGroupedBackground), Color(.systemGroupedBackground).opacity(0.95)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
    
    // MARK: - Enhanced Stories Section
    private var enhancedStoriesSection: some View {
        VStack(spacing: 0) {
            // Stories Header
            HStack {
                Text("Stories")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: {
                    showingCreateStory = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Create")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                    .shadow(color: .blue.opacity(0.4), radius: 12, x: 0, y: 6)
                }
                .scaleEffect(showingCreateStory ? 0.95 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: showingCreateStory)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            
            // Stories Scroll View
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(stories) { story in
                        Button(action: {
                            selectedStory = story
                        }) {
                            StoryView(story: story)
                                .scaleEffect(selectedStory?.id == story.id ? 0.95 : 1.0)
                                .animation(.easeInOut(duration: 0.1), value: selectedStory?.id)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 16, x: 0, y: 8)
        .padding(.horizontal, 16)
    }
    
    // MARK: - Modern Category Tabs
    private var modernCategoryTabs: some View {
        HStack(spacing: 8) {
            ForEach(["For You", "Trending", "Following"], id: \.self) { tab in
                let isSelected = selectedTab == getIndex(for: tab)
                let displayText = getDisplayText(for: tab)
                
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = getIndex(for: tab)
                    }
                }) {
                    HStack(spacing: 6) {
                        // Tab Icon
                        Image(systemName: getIconFor(tab))
                            .font(.system(size: 14, weight: .medium))
                        
                        Text(displayText)
                            .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
                    }
                    .foregroundColor(isSelected ? .white : .primary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        Group {
                            if isSelected {
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            } else {
                                Color(.systemGray6)
                            }
                        }
                    )
                    .clipShape(Capsule())
                    .shadow(color: isSelected ? Color.blue.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Content Grid
    private var contentGrid: some View {
        Group {
            switch selectedTab {
            case 0:
                ModernForYouView(viewModel: viewModel)
            case 1:
                ModernTrendingView()
            case 2:
                ModernFollowingView()
            default:
                ModernForYouView(viewModel: viewModel)
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
        .animation(.easeInOut(duration: 0.3), value: selectedTab)
    }
    
    // MARK: - Helper Methods
    private func getIndex(for tab: String) -> Int {
        switch tab {
        case "For You": return 0
        case "Trending": return 1
        case "Following": return 2
        default: return 0
        }
    }
    
    private func getIconFor(_ tab: String) -> String {
        switch tab {
        case "For You": return "heart.fill"
        case "Trending": return "flame.fill"
        case "Following": return "person.2.fill"
        default: return "heart.fill"
        }
    }
    
    private func getDisplayText(for tab: String) -> String {
        switch tab {
        case "For You": return "For You"
        case "Trending": return "Trending"
        case "Following": return "Following"
        default: return tab
        }
    }
    
    private func refreshContent() async {
        await viewModel.fetchContent(for: selectedTab)
        
        // Refresh stories
        withAnimation(.easeInOut(duration: 0.3)) {
            stories.shuffle()
        }
    }
}

// MARK: - Modern Enhanced Views
struct ModernForYouView: View {
    @ObservedObject var viewModel: ExploreViewModel
    @Namespace private var namespace
    
    let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(viewModel.filteredPosts) { post in
                NavigationLink(destination: PostDetailView(post: post)) {
                    ModernPostThumbnail(post: post)
                        .aspectRatio(1, contentMode: .fit)
                        .matchedGeometryEffect(id: post.id, in: namespace)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 100)
    }
}

struct ModernTrendingView: View {
    @StateObject private var viewModel = ExploreViewModel()
    
    let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(viewModel.filteredPosts) { post in
                NavigationLink(destination: PostDetailView(post: post)) {
                    ModernPostThumbnail(post: post)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            // Trending badge
                            VStack {
                                HStack {
                                    Spacer()
                                    Image(systemName: "flame.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.orange)
                                        .padding(6)
                                        .background(Color.black.opacity(0.7))
                                        .clipShape(Circle())
                                        .padding(8)
                                }
                                Spacer()
                            }
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 100)
        .onAppear {
            Task {
                await viewModel.fetchContent(for: 1)
            }
        }
    }
}

struct ModernFollowingView: View {
    @StateObject private var viewModel = ExploreViewModel()
    
    let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(viewModel.filteredPosts) { post in
                NavigationLink(destination: PostDetailView(post: post)) {
                    ModernPostThumbnail(post: post)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            // Following badge
                            VStack {
                                HStack {
                                    Spacer()
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.blue)
                                        .padding(6)
                                        .background(Color.black.opacity(0.7))
                                        .clipShape(Circle())
                                        .padding(8)
                                }
                                Spacer()
                            }
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 100)
        .onAppear {
            Task {
                await viewModel.fetchContent(for: 2)
            }
        }
    }
}

struct ModernPostThumbnail: View {
    let post: Post
    
    var body: some View {
        ZStack {
            // Post Image
            AsyncImage(url: URL(string: post.imageURL)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(.secondary)
                    )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            // Gradient Overlay
            LinearGradient(
                colors: [.clear, .black.opacity(0.7)],
                startPoint: .center,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            // Post Info Overlay
            VStack {
                Spacer()
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(post.authorName)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        HStack(spacing: 8) {
                            HStack(spacing: 4) {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.red)
                                Text("\(post.likes)")
                                    .font(.system(size: 10, weight: .medium))
                            }
                            .foregroundColor(.white)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "bubble.left.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.blue)
                                Text("\(post.comments)")
                                    .font(.system(size: 10, weight: .medium))
                            }
                            .foregroundColor(.white)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(.systemGray6), lineWidth: 0.5)
        )
    }
}

// MARK: - Supporting Views
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search posts, users...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Previews
struct ExploreView_Previews: PreviewProvider {
    static var previews: some View {
        ExploreView()
            .environmentObject(AuthManager.shared)
            .environmentObject(ThemeManager())
            .preferredColorScheme(.light)
    }
}

// MARK: - Updated ForYouView for Compatibility
struct ForYouView: View {
    @ObservedObject var viewModel: ExploreViewModel
    
    var body: some View {
        ModernForYouView(viewModel: viewModel)
    }
}
