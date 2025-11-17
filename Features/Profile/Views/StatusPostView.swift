import SwiftUI

struct StatusPostView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var posts: [StatusPost] = StatusPost.samplePosts
    @State private var showingCreatePost = false
    @State private var selectedPost: StatusPost?
    @State private var isRefreshing = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            statusPostHeader
            
            // Create Post Button
            createPostButton
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            
            // Posts List
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(posts) { post in
                        StatusPostCard(post: post)
                            .onTapGesture {
                                selectedPost = post
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
            .refreshable {
                await refreshPosts()
            }
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showingCreatePost) {
            CreateStatusPostView { newPost in
                withAnimation(.spring()) {
                    posts.insert(newPost, at: 0)
                }
            }
        }
        .sheet(item: $selectedPost) { post in
            StatusDetailView(post: post)
        }
    }
    
    // MARK: - Status Post Header
    private var statusPostHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Recent Posts")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(themeManager.text)
                
                Text("\(posts.count) posts")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(themeManager.secondaryText)
            }
            
            Spacer()
            
            Button(action: {
                showingCreatePost = true
            }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(themeManager.primary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    // MARK: - Create Post Button
    private var createPostButton: some View {
        Button(action: {
            showingCreatePost = true
        }) {
            HStack(spacing: 12) {
                Image("user-profile-image")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                
                Text("What's on your mind?")
                    .font(.system(size: 16))
                    .foregroundColor(themeManager.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Image(systemName: "photo")
                    .font(.system(size: 20))
                    .foregroundColor(themeManager.primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(themeManager.cardBackground)
            .cornerRadius(25)
            .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Refresh Posts
    private func refreshPosts() async {
        isRefreshing = true
        
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Add some new posts or refresh existing ones
        let newPost = StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: "Fresh thoughts coming your way! 🚀",
            imageName: nil,
            timestamp: Date(),
            backgroundColor: .blue,
            textColor: .white,
            postType: .status
        )
        
        await MainActor.run {
            withAnimation(.spring()) {
                posts.insert(newPost, at: 0)
            }
            isRefreshing = false
        }
    }
}

// MARK: - Status Post Card
struct StatusPostCard: View {
    let post: StatusPost
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var isLiked = false
    @State private var likeCount = 0
    @State private var showingComments = false
    @State private var showingShareSheet = false
    @State private var animateHeart = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Post Header
            postHeader
            
            // Post Content
            postContent
            
            // Post Actions
            postActions
        }
        .background(themeManager.cardBackground)
        .cornerRadius(16)
        .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 4)
        .onAppear {
            likeCount = Int.random(in: 15...200)
        }
        .sheet(isPresented: $showingComments) {
            StatusCommentsView(post: post)
        }
        .sheet(isPresented: $showingShareSheet) {
            StatusShareView(post: post)
        }
    }
    
    // MARK: - Post Header
    private var postHeader: some View {
        HStack(spacing: 12) {
            Image(post.userImage)
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 50)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(themeManager.border, lineWidth: 1)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(post.username)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                    
                    if post.username == "@sbkeonta_" {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.blue)
                    }
                }
                
                HStack(spacing: 4) {
                    Text(post.timestamp, style: .relative)
                        .font(.system(size: 13))
                        .foregroundColor(themeManager.secondaryText)
                    
                    if post.postType == .status {
                        Image(systemName: "globe")
                            .font(.system(size: 11))
                            .foregroundColor(themeManager.secondaryText)
                    }
                }
            }
            
            Spacer()
            
            Menu {
                Button(action: {}) {
                    Label("Save Post", systemImage: "bookmark")
                }
                Button(action: {}) {
                    Label("Copy Link", systemImage: "link")
                }
                Button(action: {}) {
                    Label("Report", systemImage: "exclamationmark.triangle")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16))
                    .foregroundColor(themeManager.secondaryText)
                    .padding(8)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }
    
    // MARK: - Post Content
    private var postContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Text Content
            if post.postType == .textOnly {
                // Special styling for text-only posts
                Text(post.content)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundColor(post.textColor)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 40)
                    .frame(maxWidth: .infinity)
                    .background(
                        LinearGradient(
                            colors: [post.backgroundColor, post.backgroundColor.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(16)
                    .padding(.horizontal, 16)
            } else {
                // Regular post styling
                Text(post.content)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(themeManager.text)
                    .lineSpacing(4)
                    .padding(.horizontal, 16)
            }
            
            // Image if available
            if let imageName = post.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .cornerRadius(12)
                    .padding(.horizontal, 16)
            }
            
            // Quote styling for shared content
            if post.postType == .quote {
                HStack {
                    Rectangle()
                        .fill(themeManager.primary)
                        .frame(width: 4)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Shared from @inspiration")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(themeManager.secondaryText)
                        
                        Text(post.content)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(themeManager.text)
                            .italic()
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(themeManager.primary.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal, 16)
            }
        }
        .padding(.bottom, 16)
    }
    
    // MARK: - Post Actions
    private var postActions: some View {
        VStack(spacing: 12) {
            // Engagement Stats
            if likeCount > 0 {
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                        
                        Text("\(likeCount)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(themeManager.secondaryText)
                    }
                    
                    Spacer()
                    
                    Text("12 comments • 3 shares")
                        .font(.system(size: 14))
                        .foregroundColor(themeManager.secondaryText)
                }
                .padding(.horizontal, 16)
                
                Divider()
                    .padding(.horizontal, 16)
            }
            
            // Action Buttons
            HStack(spacing: 0) {
                // Like Button
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isLiked.toggle()
                        likeCount += isLiked ? 1 : -1
                        animateHeart = true
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        animateHeart = false
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(isLiked ? .red : themeManager.secondaryText)
                            .scaleEffect(animateHeart ? 1.3 : 1.0)
                        
                        Text("Like")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(isLiked ? .red : themeManager.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Comment Button
                Button(action: {
                    showingComments = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "bubble.right")
                            .font(.system(size: 20))
                            .foregroundColor(themeManager.secondaryText)
                        
                        Text("Comment")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(themeManager.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Share Button
                Button(action: {
                    showingShareSheet = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 20))
                            .foregroundColor(themeManager.secondaryText)
                        
                        Text("Share")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(themeManager.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Create Status Post View
struct CreateStatusPostView: View {
    let onPost: (StatusPost) -> Void
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    
    @State private var postText = ""
    @State private var selectedBackground = Color.blue
    @State private var selectedTextColor = Color.white
    @State private var selectedPostType: StatusPost.PostType = .status
    
    private let backgroundColors: [Color] = [
        .blue, .purple, .pink, .red, .orange, .yellow, .green, .teal, .indigo, .black
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Post Type Selector
                postTypeSelector
                
                // Text Editor
                textEditor
                
                // Background Customization
                if selectedPostType == .textOnly {
                    backgroundCustomization
                }
                
                Spacer()
            }
            .background(themeManager.background)
            .navigationTitle("Create Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Post") {
                        createPost()
                    }
                    .disabled(postText.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    // MARK: - Post Type Selector
    private var postTypeSelector: some View {
        HStack(spacing: 20) {
            ForEach(StatusPost.PostType.allCases, id: \.self) { type in
                Button(action: {
                    selectedPostType = type
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: type.iconName)
                            .font(.system(size: 24))
                            .foregroundColor(selectedPostType == type ? themeManager.primary : themeManager.secondaryText)
                        
                        Text(type.title)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(selectedPostType == type ? themeManager.primary : themeManager.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        selectedPostType == type ? themeManager.primary.opacity(0.1) : Color.clear
                    )
                    .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    // MARK: - Text Editor
    private var textEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image("user-profile-image")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("@sbkeonta_")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                    
                    Text("Public")
                        .font(.system(size: 12))
                        .foregroundColor(themeManager.secondaryText)
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            
            // Text Input
            if selectedPostType == .textOnly {
                ZStack {
                    Rectangle()
                        .fill(selectedBackground)
                        .frame(height: 200)
                        .cornerRadius(16)
                    
                    TextEditor(text: $postText)
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundColor(selectedTextColor)
                        .multilineTextAlignment(.center)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .padding()
                }
                .padding(.horizontal, 16)
            } else {
                TextEditor(text: $postText)
                    .font(.system(size: 18))
                    .foregroundColor(themeManager.text)
                    .frame(minHeight: 120)
                    .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Background Customization
    private var backgroundCustomization: some View {
        VStack(spacing: 16) {
            Text("Background")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(themeManager.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(backgroundColors, id: \.self) { color in
                        Button(action: {
                            selectedBackground = color
                        }) {
                            Circle()
                                .fill(color)
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Circle()
                                        .stroke(selectedBackground == color ? themeManager.primary : Color.clear, lineWidth: 3)
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Create Post
    private func createPost() {
        let newPost = StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: postText,
            imageName: nil,
            timestamp: Date(),
            backgroundColor: selectedBackground,
            textColor: selectedTextColor,
            postType: selectedPostType
        )
        
        onPost(newPost)
        dismiss()
    }
}

// MARK: - Enhanced Status Post Model
struct StatusPost: Identifiable {
    let id = UUID()
    let username: String
    let userImage: String
    let content: String
    let imageName: String?
    let timestamp: Date
    let backgroundColor: Color
    let textColor: Color
    let postType: PostType
    
    enum PostType: String, CaseIterable {
        case status = "Status"
        case textOnly = "Text Only"
        case quote = "Quote"
        case thought = "Thought"
        
        var iconName: String {
            switch self {
            case .status: return "text.bubble"
            case .textOnly: return "textformat.size"
            case .quote: return "quote.bubble"
            case .thought: return "lightbulb"
            }
        }
        
        var title: String {
            return rawValue
        }
    }
    
    static let samplePosts: [StatusPost] = [
        StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: "Success is not final, failure is not fatal: it is the courage to continue that counts.",
            imageName: nil,
            timestamp: Date().addingTimeInterval(-300),
            backgroundColor: .blue,
            textColor: .white,
            postType: .textOnly
        ),
        StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: "dont trust no hoe😂",
            imageName: nil,
            timestamp: Date().addingTimeInterval(-1200),
            backgroundColor: .clear,
            textColor: .primary,
            postType: .status
        ),
        StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: "The only way to do great work is to love what you do.",
            imageName: nil,
            timestamp: Date().addingTimeInterval(-3600),
            backgroundColor: .purple,
            textColor: .white,
            postType: .quote
        ),
        StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: "100k - 1M - 10M🤝🏾",
            imageName: nil,
            timestamp: Date().addingTimeInterval(-7200),
            backgroundColor: .clear,
            textColor: .primary,
            postType: .status
        ),
        StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: "Every moment is a fresh beginning.",
            imageName: nil,
            timestamp: Date().addingTimeInterval(-10800),
            backgroundColor: .green,
            textColor: .white,
            postType: .thought
        ),
        StatusPost(
            username: "@sbkeonta_",
            userImage: "user-profile-image",
            content: "broke hoes gone love u the most.",
            imageName: nil,
            timestamp: Date().addingTimeInterval(-14400),
            backgroundColor: .clear,
            textColor: .primary,
            postType: .status
        )
    ]
}

// MARK: - Supporting Views
struct StatusCommentsView: View {
    let post: StatusPost
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Comments")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("Comments for: \(post.content)")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Comments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct StatusShareView: View {
    let post: StatusPost
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Share Post")
                    .font(.title)
                    .padding()
                
                Spacer()
                
                Text("Share options for: \(post.content)")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct StatusDetailView: View {
    let post: StatusPost
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack {
                    StatusPostCard(post: post)
                        .padding()
                    
                    Spacer()
                }
            }
            .navigationTitle("Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#if DEBUG
struct StatusPostView_Previews: PreviewProvider {
    static var previews: some View {
        StatusPostView()
            .environmentObject(ThemeManager.shared)
    }
}
#endif