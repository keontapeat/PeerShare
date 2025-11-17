import SwiftUI
import Combine

struct FeedView: View {
    // Environment objects for theme and auth
    @EnvironmentObject private var themeManager: ThemeManager
    @EnvironmentObject private var authManager: AuthManager
    
    // State for managing feed interactions
    @State private var isRefreshing = false
    @State private var showingCreatePost = false
    @State private var selectedPost: FeedPost? = nil
    @State private var scrollOffset: CGFloat = 0
    @State private var isScrolling = false
    
    // Stories state - same as explore view
    @State private var stories = Story.sampleStories
    
    // Sample posts from mock data
    @State private var posts = FeedPost.mockPosts
    
    var body: some View {
        ZStack {
            // Main background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            // Main content
            ScrollView {
                LazyVStack(spacing: 8) {
                    // Enhanced Story section with same design as explore
                    FeedStoriesSection(stories: stories)
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                    
                    // Create post section
                    CreatePostPrompt(action: {
                        showingCreatePost = true
                    })
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                    
                    // Feed posts
                    ForEach(posts) { post in
                        FeedPostCard(post: post)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 8)
                            .onAppear {
                                // Preload next posts when reaching near end
                                if post.id == posts.last?.id {
                                    loadMorePosts()
                                }
                            }
                    }
                    
                    // Loading indicator at bottom
                    if isRefreshing {
                        ProgressView()
                            .frame(height: 50)
                            .scaleEffect(1.2)
                            .padding(.top, 20)
                    }
                    
                    // Bottom padding for last post
                    Color.clear
                        .frame(height: 100)
                }
                .padding(.top, 1)
            }
            .refreshable {
                await refreshFeed()
            }
            .coordinateSpace(name: "scroll")
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingCreatePost) {
            CreatePostView()
        }
    }
    
    // MARK: - Private Methods
    private func refreshFeed() async {
        isRefreshing = true
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Shuffle posts and stories to simulate new content
        withAnimation(.easeInOut(duration: 0.3)) {
            posts.shuffle()
            stories.shuffle()
        }
        
        isRefreshing = false
    }
    
    private func loadMorePosts() {
        // Simulate loading more posts
        let newPosts = FeedPost.mockPosts.shuffled().prefix(3)
        posts.append(contentsOf: newPosts)
    }
}

// MARK: - Feed Stories Section (Same as Explore)
struct FeedStoriesSection: View {
    let stories: [Story]
    @State private var selectedStory: Story?
    @State private var showingCreateStory = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Stories header
            HStack {
                Text("Stories")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: {
                    showingCreateStory = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Add")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
            
            // Stories scroll view
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    // Your story (create story)
                    EnhancedCreateStoryButton()
                    
                    // Friends' stories - using same StoryView as explore
                    ForEach(stories) { story in
                        Button(action: {
                            selectedStory = story
                        }) {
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
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        .padding(.horizontal, 16)
        .fullScreenCover(item: $selectedStory) { story in
            StoryDetailView(story: story)
        }
        .sheet(isPresented: $showingCreateStory) {
            CreateStoryOptionsView()
        }
    }
}

// MARK: - Enhanced Create Story Button
struct EnhancedCreateStoryButton: View {
    @State private var showingCreateStory = false
    @State private var bounceScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // Background circle - Made consistent with other stories
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [.purple, .blue, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 80, height: 80)
                    .scaleEffect(bounceScale)
                
                // Profile image - Made consistent with other stories
                Image("user-profile-image")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 74, height: 74)
                    .clipShape(Circle())
                    .scaleEffect(bounceScale)
                
                // Plus icon - Adjusted position for consistent sizing
                ZStack {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 24, height: 24)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
                .offset(x: 26, y: 26)
            }
            .onAppear {
                startBouncing()
            }
            
            Text("Your Story")
                .font(.caption)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .frame(width: 80)
                .lineLimit(1)
        }
        .frame(width: 80) // Made consistent with other stories
        .onTapGesture {
            showingCreateStory = true
        }
        .sheet(isPresented: $showingCreateStory) {
            CreateStoryOptionsView()
        }
    }
    
    /// Starts the bounce animation loop - Same as other stories
    private func startBouncing() {
        Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.6)) {
                bounceScale = bounceScale == 1.0 ? 1.1 : 1.0
            }
        }
    }
}

// MARK: - Create Story Options View
struct CreateStoryOptionsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showingCamera = false
    @State private var showingPhotoLibrary = false
    @State private var showingTextStory = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 20) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.purple, .blue, .pink],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "camera.fill")
                            .font(.system(size: 30, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Create Story")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(themeManager.text)
                        
                        Text("Share your moment with friends")
                            .font(.system(size: 16))
                            .foregroundColor(themeManager.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 60)
                .padding(.bottom, 40)
                
                // Options
                VStack(spacing: 20) {
                    // Camera Option
                    StoryOptionButton(
                        icon: "camera.fill",
                        title: "Camera",
                        subtitle: "Take a photo or video",
                        color: .blue,
                        action: {
                            showingCamera = true
                        }
                    )
                    
                    // Photo Library Option
                    StoryOptionButton(
                        icon: "photo.on.rectangle",
                        title: "Photo Library",
                        subtitle: "Choose from your photos",
                        color: .green,
                        action: {
                            showingPhotoLibrary = true
                        }
                    )
                    
                    // Text Story Option
                    StoryOptionButton(
                        icon: "textformat.size",
                        title: "Text Story",
                        subtitle: "Create a text-only story",
                        color: .purple,
                        action: {
                            showingTextStory = true
                        }
                    )
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .background(
                LinearGradient(
                    colors: [themeManager.background, themeManager.background.opacity(0.95)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("Create Story")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(themeManager.primary)
                }
            }
        }
        .fullScreenCover(isPresented: $showingCamera) {
            if #available(iOS 16.0, *) {
                CreateStoryView()
                    .environmentObject(themeManager)
            } else {
                // Fallback for older iOS versions
                SafeCreateStoryView()
                    .environmentObject(themeManager)
            }
        }
        .sheet(isPresented: $showingPhotoLibrary) {
            PhotoLibraryPicker { selectedImage in
                if let image = selectedImage {
                    // Handle selected image for story creation
                    handleImageSelection(image)
                }
            }
        }
        .sheet(isPresented: $showingTextStory) {
            CreateTextStoryView()
        }
    }
    
    private func handleImageSelection(_ image: UIImage) {
        // Create story with selected image
        dismiss()
    }
}

// MARK: - Story Option Button
struct StoryOptionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(color.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(color)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(themeManager.text)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(themeManager.secondaryText)
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(themeManager.secondaryText)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(themeManager.cardBackground)
            .cornerRadius(16)
            .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Create Text Story View
struct CreateTextStoryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var storyText = ""
    @State private var selectedBackground = Color.blue
    @State private var selectedTextColor = Color.white
    
    private let backgroundColors: [Color] = [
        .blue, .purple, .pink, .red, .orange, .yellow, .green, .teal, .indigo, .black
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Text Editor
                ZStack {
                    Rectangle()
                        .fill(selectedBackground)
                        .frame(height: 300)
                        .cornerRadius(20)
                    
                    TextEditor(text: $storyText)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(selectedTextColor)
                        .multilineTextAlignment(.center)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .padding()
                }
                .padding(.horizontal, 20)
                .padding(.top, 40)
                
                // Background Colors
                VStack(spacing: 20) {
                    Text("Background Color")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(themeManager.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(backgroundColors, id: \.self) { color in
                                Button(action: {
                                    selectedBackground = color
                                }) {
                                    Circle()
                                        .fill(color)
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Circle()
                                                .stroke(selectedBackground == color ? Color.white : Color.clear, lineWidth: 3)
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 40)
                
                Spacer()
            }
            .background(themeManager.background)
            .navigationTitle("Text Story")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(themeManager.primary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Share") {
                        // Handle text story creation
                        dismiss()
                    }
                    .disabled(storyText.isEmpty)
                    .foregroundColor(storyText.isEmpty ? themeManager.secondaryText : themeManager.primary)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Enhanced Create Post Prompt
struct CreatePostPrompt: View {
    let action: () -> Void
    @State private var showingPhotoLibrary = false
    @State private var showingCamera = false
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 16) {
            // Main prompt with enhanced styling
            Button(action: action) {
                HStack(spacing: 12) {
                    // Profile image with status ring
                    ZStack {
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                            .frame(width: 44, height: 44)
                        
                        Image("user-profile-image")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("What's on your mind?")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text("Share your thoughts with friends...")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary.opacity(0.7))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // Quick action buttons
            HStack(spacing: 0) {
                QuickActionButton(
                    icon: "photo.fill",
                    title: "Photo",
                    color: .green,
                    action: { showingPhotoLibrary = true }
                )
                
                Divider()
                    .frame(height: 30)
                
                QuickActionButton(
                    icon: "camera.fill",
                    title: "Camera",
                    color: .blue,
                    action: { showingCamera = true }
                )
                
                Divider()
                    .frame(height: 30)
                
                QuickActionButton(
                    icon: "location.fill",
                    title: "Location",
                    color: .red,
                    action: action
                )
                
                Divider()
                    .frame(height: 30)
                
                QuickActionButton(
                    icon: "face.smiling.fill",
                    title: "Feeling",
                    color: .orange,
                    action: action
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
            )
        }
        .sheet(isPresented: $showingPhotoLibrary) {
            PhotoLibraryPicker { selectedImage in
                if let image = selectedImage {
                    handlePostImageSelection(image)
                }
            }
        }
        .sheet(isPresented: $showingCamera) {
            if #available(iOS 16.0, *) {
                CreateStoryView()
            } else {
                SafeCreateStoryView()
            }
        }
    }
    
    private func handlePostImageSelection(_ image: UIImage) {
        // Handle image selection for post creation
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Enhanced Feed Post Card
struct FeedPostCard: View {
    @ObservedObject var post: FeedPost
    @State private var showingLikeAnimation = false
    @State private var showingCommentSheet = false
    @State private var showingShareSheet = false
    @State private var animationScale: CGFloat = 1.0
    @State private var isDoubleTapped = false
    @State private var showingFullImage = false
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Enhanced post header
            EnhancedPostHeader(post: post)
                .padding(.bottom, 12)
            
            // Post content with better typography
            if !post.content.isEmpty {
                EnhancedPostContent(content: post.content)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
            
            // Enhanced media content
            if post.imageName != nil || post.videoURL != nil {
                EnhancedPostMediaView(post: post, showingFullImage: $showingFullImage)
                    .onTapGesture(count: 2) {
                        doubleTapToLike()
                    }
                    .onTapGesture(count: 1) {
                        if post.imageName != nil {
                            showingFullImage = true
                        }
                    }
            }
            
            // Enhanced engagement section
            VStack(spacing: 12) {
                // Engagement stats with better design
                EnhancedPostStats(post: post)
                    .padding(.horizontal, 16)
                
                // Subtle divider
                Rectangle()
                    .fill(Color(.systemGray6))
                    .frame(height: 1)
                    .padding(.horizontal, 16)
                
                // Enhanced action buttons
                EnhancedPostActions(
                    post: post,
                    onLike: { likePost() },
                    onComment: { showingCommentSheet = true },
                    onShare: { showingShareSheet = true }
                )
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
        .overlay(
            // Enhanced double tap animation
            ZStack {
                Circle()
                    .fill(Color.black.opacity(0.1))
                    .frame(width: 100, height: 100)
                    .scaleEffect(isDoubleTapped ? 1.2 : 0.1)
                    .opacity(isDoubleTapped ? 0.3 : 0)
                
                Image(systemName: "heart.fill")
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(.red)
                    .scaleEffect(isDoubleTapped ? 1.2 : 0.1)
                    .opacity(isDoubleTapped ? 0.9 : 0)
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isDoubleTapped)
        )
        .sheet(isPresented: $showingCommentSheet) {
            FeedCommentsSheet(post: post)
        }
        .sheet(isPresented: $showingShareSheet) {
            FeedShareSheet(activityItems: ["Check out this post from \(post.authorName)!"])
        }
        .fullScreenCover(isPresented: $showingFullImage) {
            if let imageName = post.imageName {
                FullScreenImageView(imageName: imageName)
            }
        }
    }
    
    private func likePost() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            post.toggleLike()
            
            // Haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    private func doubleTapToLike() {
        if !post.isLiked {
            post.toggleLike()
        }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isDoubleTapped = true
        }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            isDoubleTapped = false
        }
    }
}

// MARK: - Enhanced Post Header
struct EnhancedPostHeader: View {
    let post: FeedPost
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        HStack(spacing: 12) {
            // Profile image with verified badge
            ZStack {
                Image(post.authorImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 0.5)
                    )
                
                // Verified badge if applicable
                if post.authorName == "michael-blackson-2" {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                        .background(Circle().fill(Color(.systemBackground)))
                        .offset(x: 16, y: 16)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(post.authorName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    if post.authorName == "michael-blackson-2" {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.blue)
                    }
                }
                
                HStack(spacing: 8) {
                    Text(post.timestamp, style: .relative)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Circle()
                        .fill(Color.secondary)
                        .frame(width: 3, height: 3)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "globe")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        
                        Text("Public")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Enhanced menu button
            Menu {
                Button(action: {}) {
                    Label("Save Post", systemImage: "bookmark")
                }
                Button(action: {}) {
                    Label("Copy Link", systemImage: "link")
                }
                Button(action: {}) {
                    Label("Hide Post", systemImage: "eye.slash")
                }
                Button(action: {}) {
                    Label("Report Post", systemImage: "exclamationmark.triangle")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color(.systemGray6)))
                    .contentShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
}

// MARK: - Enhanced Post Content
struct EnhancedPostContent: View {
    let content: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(content)
                .font(.system(size: 16, weight: .regular))
                .lineSpacing(4)
                .foregroundColor(.primary)
                .lineLimit(isExpanded ? nil : 4)
                .animation(.easeInOut(duration: 0.2), value: isExpanded)
            
            if content.count > 200 {
                Button(action: { 
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                }) {
                    Text(isExpanded ? "Show less" : "See more")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
        }
    }
}

// MARK: - Enhanced Post Media View
struct EnhancedPostMediaView: View {
    let post: FeedPost
    @Binding var showingFullImage: Bool
    
    var body: some View {
        if let imageName = post.imageName {
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity)
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .clipped()
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        } else if let videoURL = post.videoURL {
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(.systemGray6), Color(.systemGray5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 300)
                    .cornerRadius(12)
                
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.7))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "play.fill")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    Text("Video")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                }
            }
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
    }
}

// MARK: - Enhanced Post Stats
struct EnhancedPostStats: View {
    let post: FeedPost
    
    var body: some View {
        HStack(spacing: 16) {
            // Reaction indicators
            if post.likes > 0 {
                HStack(spacing: 6) {
                    HStack(spacing: -6) {
                        ReactionIcon(type: .like, color: .blue)
                        ReactionIcon(type: .heart, color: .red)
                        ReactionIcon(type: .laugh, color: .orange)
                    }
                    
                    Text("\(post.likes)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            HStack(spacing: 20) {
                if post.comments > 0 {
                    Button(action: {}) {
                        Text("\(post.comments) comments")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                
                Text("12 shares")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Reaction Icon
struct ReactionIcon: View {
    enum ReactionType {
        case like, heart, laugh
    }
    
    let type: ReactionType
    let color: Color
    
    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: 20, height: 20)
            
            Image(systemName: iconName)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
        }
    }
    
    private var iconName: String {
        switch type {
        case .like: return "hand.thumbsup.fill"
        case .heart: return "heart.fill"
        case .laugh: return "face.smiling.fill"
        }
    }
}

// MARK: - Enhanced Post Actions
struct EnhancedPostActions: View {
    let post: FeedPost
    let onLike: () -> Void
    let onComment: () -> Void
    let onShare: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            EnhancedActionButton(
                icon: post.isLiked ? "heart.fill" : "heart",
                text: "Like",
                color: post.isLiked ? .red : .secondary,
                action: onLike
            )
            
            EnhancedActionButton(
                icon: "bubble.left",
                text: "Comment",
                color: .secondary,
                action: onComment
            )
            
            EnhancedActionButton(
                icon: "square.and.arrow.up",
                text: "Share",
                color: .secondary,
                action: onShare
            )
        }
    }
}

// MARK: - Enhanced Action Button
struct EnhancedActionButton: View {
    let icon: String
    let text: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(color)
                
                Text(text)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(color)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color == .red ? Color.red.opacity(0.1) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Full Screen Image View
struct FullScreenImageView: View {
    let imageName: String
    @Environment(\.dismiss) private var dismiss
    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)
                
                Spacer()
                
                Image(imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(scale)
                    .offset(offset)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { value in
                                scale = value
                            }
                            .onEnded { _ in
                                withAnimation(.spring()) {
                                    scale = max(1.0, min(scale, 3.0))
                                }
                            }
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                offset = value.translation
                            }
                            .onEnded { _ in
                                withAnimation(.spring()) {
                                    offset = .zero
                                }
                            }
                    )
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Enhanced Feed Comments Sheet
struct FeedCommentsSheet: View {
    @ObservedObject var post: FeedPost
    @Environment(\.dismiss) private var dismiss
    @State private var newCommentText = ""
    @State private var comments: [FeedComment] = []
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Post preview
                PostPreview(post: post)
                
                Divider()
                
                // Comments list
                if comments.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "bubble.left")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        
                        Text("No comments yet")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text("Be the first to comment!")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(comments) { comment in
                                FeedCommentRowView(comment: comment)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                
                                Divider()
                                    .padding(.leading, 64)
                            }
                        }
                        .padding(.top, 8)
                    }
                }
                
                // Comment input
                CommentInputView(
                    text: $newCommentText,
                    isFocused: $isTextFieldFocused,
                    onSend: {
                        addComment()
                    }
                )
            }
            .navigationTitle("Comments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadComments()
        }
    }
    
    private func loadComments() {
        // Load existing comments or create mock comments
        comments = FeedComment.mockComments
    }
    
    private func addComment() {
        guard !newCommentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let newComment = FeedComment(
            id: UUID().uuidString,
            authorName: "You",
            authorImageName: "user-profile-image",
            content: newCommentText,
            timestamp: Date(),
            likes: 0
        )
        
        withAnimation(.easeInOut(duration: 0.3)) {
            comments.append(newComment)
            post.comments += 1
        }
        
        newCommentText = ""
        isTextFieldFocused = false
    }
}

// MARK: - Post Preview in Comments
struct PostPreview: View {
    let post: FeedPost
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author info
            HStack(spacing: 12) {
                Image(post.authorImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.authorName)
                        .font(.system(size: 15, weight: .semibold))
                    
                    Text(post.timestamp, style: .relative)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Content
            if !post.content.isEmpty {
                Text(post.content)
                    .font(.system(size: 15))
                    .lineLimit(3)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
    }
}

// MARK: - Feed Comment Row View
struct FeedCommentRowView: View {
    let comment: FeedComment
    @State private var isLiked = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Profile image
            Image(comment.authorImageName)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 36, height: 36)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 6) {
                // Comment bubble
                VStack(alignment: .leading, spacing: 4) {
                    Text(comment.authorName)
                        .font(.system(size: 13, weight: .semibold))
                    
                    Text(comment.content)
                        .font(.system(size: 15))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                // Comment actions
                HStack(spacing: 16) {
                    Button(action: { isLiked.toggle() }) {
                        HStack(spacing: 4) {
                            Image(systemName: isLiked ? "heart.fill" : "heart")
                                .font(.system(size: 12))
                                .foregroundColor(isLiked ? .red : .secondary)
                            
                            if comment.likes > 0 {
                                Text("\(comment.likes)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Button(action: {}) {
                        Text("Reply")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    Text(comment.timestamp, style: .relative)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                .padding(.leading, 4)
            }
            
            Spacer()
        }
    }
}

// MARK: - Comment Input View
struct CommentInputView: View {
    @Binding var text: String
    @FocusState.Binding var isFocused: Bool
    let onSend: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image("user-profile-image")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 32, height: 32)
                .clipShape(Circle())
            
            HStack(spacing: 8) {
                TextField("Write a comment...", text: $text, axis: .vertical)
                    .textFieldStyle(PlainTextFieldStyle())
                    .focused($isFocused)
                    .lineLimit(1...4)
                
                Button(action: onSend) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(text.isEmpty ? .secondary : .blue)
                }
                .disabled(text.isEmpty)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(20)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: -2)
    }
}

// MARK: - Feed Comment Model
struct FeedComment: Identifiable {
    let id: String
    let authorName: String
    let authorImageName: String
    let content: String
    let timestamp: Date
    let likes: Int
    
    static let mockComments: [FeedComment] = [
        FeedComment(
            id: "1",
            authorName: "bopfrm2800",
            authorImageName: "friend_profile2",
            content: "Fire bro! 🔥",
            timestamp: Date().addingTimeInterval(-300),
            likes: 5
        ),
        FeedComment(
            id: "2",
            authorName: "kleanupman__",
            authorImageName: "friend_profile3",
            content: "This is exactly what I needed to see today! Keep grinding! 💪",
            timestamp: Date().addingTimeInterval(-600),
            likes: 12
        ),
        FeedComment(
            id: "3",
            authorName: "head_finder",
            authorImageName: "friend_profile4",
            content: "Where did you get that chain from? ⛓️",
            timestamp: Date().addingTimeInterval(-900),
            likes: 3
        ),
        FeedComment(
            id: "4",
            authorName: "official.wayp",
            authorImageName: "friend_profile5",
            content: "Money talks! 💰",
            timestamp: Date().addingTimeInterval(-1200),
            likes: 8
        )
    ]
}

// MARK: - Feed Share Sheet
struct FeedShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview Provider
#if DEBUG
struct FeedView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            FeedView()
                .environmentObject(ThemeManager())
                .environmentObject(AuthManager.shared)
        }
        .preferredColorScheme(.light)
        .previewDisplayName("Light Mode")
        
        NavigationView {
            FeedView()
                .environmentObject(ThemeManager())
                .environmentObject(AuthManager.shared)
        }
        .preferredColorScheme(.dark)
        .previewDisplayName("Dark Mode")
    }
}
#endif