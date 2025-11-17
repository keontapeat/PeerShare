import SwiftUI
import AVKit

// MARK: - Reels View (TikTok-style vertical scroll)
struct ReelsView: View {
    @StateObject private var viewModel = ReelsViewModel()
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var currentIndex = 0
    @State private var dragOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            TabView(selection: $currentIndex) {
                ForEach(Array(viewModel.reels.enumerated()), id: \.element.id) { index, reel in
                    ReelPlayerView(reel: reel, isCurrentReel: currentIndex == index)
                        .tag(index)
                        .onAppear {
                            viewModel.trackView(for: reel)
                            if index == viewModel.reels.count - 2 {
                                viewModel.loadMoreReels()
                            }
                        }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
            .onChange(of: currentIndex) { oldValue, newValue in
                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()
            }
            
            // Top Bar
            VStack {
                reelsTopBar
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Top Bar
    private var reelsTopBar: some View {
        HStack(spacing: 20) {
            Text("Following")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            
            Text("For You")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .overlay(
                    Rectangle()
                        .frame(height: 2)
                        .foregroundColor(.white)
                        .offset(y: 12)
                )
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .background(
            LinearGradient(
                colors: [.black.opacity(0.7), .clear],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

// MARK: - Reel Player View
struct ReelPlayerView: View {
    @ObservedObject var reel: Reel
    let isCurrentReel: Bool
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var player: AVPlayer?
    @State private var isPlaying = true
    @State private var showingComments = false
    @State private var showingShareSheet = false
    @State private var showingProfile = false
    @State private var doubleTapLocation: CGPoint = .zero
    @State private var showDoubleTapHeart = false
    @State private var watchStartTime: Date?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                // Video Player
                VideoPlayer(player: player)
                    .ignoresSafeArea()
                    .onAppear {
                        setupPlayer()
                    }
                    .onDisappear {
                        player?.pause()
                    }
                    .onChange(of: isCurrentReel) { oldValue, newValue in
                        if newValue {
                            player?.play()
                            isPlaying = true
                            watchStartTime = Date()
                        } else {
                            player?.pause()
                            isPlaying = false
                            recordWatchTime()
                        }
                    }
                    .onTapGesture(count: 2) { location in
                        handleDoubleTap(at: location, in: geometry)
                    }
                    .onTapGesture {
                        togglePlayPause()
                    }
                
                // Double Tap Heart Animation
                if showDoubleTapHeart {
                    doubleTapHeartView
                }
                
                // Gradient Overlays
                gradientOverlays
                
                // Right Side Actions
                rightSideActions
                    .padding(.trailing, 12)
                    .padding(.bottom, 100)
                
                // Bottom Info
                reelBottomInfo
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
            }
        }
        .sheet(isPresented: $showingComments) {
            ReelCommentsView(reel: reel)
        }
        .sheet(isPresented: $showingShareSheet) {
            ReelShareView(reel: reel)
        }
        .sheet(isPresented: $showingProfile) {
            ProfileView()
                .environmentObject(themeManager)
        }
    }
    
    // MARK: - Video Player Setup
    private func setupPlayer() {
        guard player == nil else { return }
        // In production, use actual video URL
        // player = AVPlayer(url: URL(string: reel.videoURL)!)
        player = AVPlayer() // Placeholder
        if isCurrentReel {
            player?.play()
            watchStartTime = Date()
        }
        
        // Loop video
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem,
            queue: .main
        ) { _ in
            player?.seek(to: .zero)
            player?.play()
            reel.loopCount += 1
        }
    }
    
    private func togglePlayPause() {
        isPlaying.toggle()
        if isPlaying {
            player?.play()
        } else {
            player?.pause()
        }
    }
    
    private func handleDoubleTap(at location: CGPoint, in geometry: GeometryProxy) {
        doubleTapLocation = location
        showDoubleTapHeart = true
        
        if !reel.isLiked {
            reel.toggleLike()
        }
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            showDoubleTapHeart = false
        }
    }
    
    private func recordWatchTime() {
        guard let startTime = watchStartTime else { return }
        let watchTime = Date().timeIntervalSince(startTime)
        reel.recordWatchTime(watchTime)
    }
    
    // MARK: - Double Tap Heart
    private var doubleTapHeartView: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 100, weight: .bold))
            .foregroundColor(.white)
            .position(doubleTapLocation)
            .scaleEffect(showDoubleTapHeart ? 1.2 : 0.3)
            .opacity(showDoubleTapHeart ? 0.9 : 0)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: showDoubleTapHeart)
    }
    
    // MARK: - Gradient Overlays
    private var gradientOverlays: some View {
        Group {
            // Top Gradient
            LinearGradient(
                colors: [.black.opacity(0.4), .clear],
                startPoint: .top,
                endPoint: .center
            )
            .frame(height: 200)
            .frame(maxHeight: .infinity, alignment: .top)
            
            // Bottom Gradient
            LinearGradient(
                colors: [.clear, .black.opacity(0.6)],
                startPoint: .center,
                endPoint: .bottom
            )
            .frame(height: 300)
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
    
    // MARK: - Right Side Actions
    private var rightSideActions: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Author Profile
            Button(action: { showingProfile = true }) {
                ZStack(alignment: .bottom) {
                    AsyncImage(url: URL(string: reel.authorImageURL)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Image(reel.authorImageURL)
                            .resizable()
                            .scaledToFill()
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    
                    // Plus button for follow
                    Circle()
                        .fill(Color.red)
                        .frame(width: 20, height: 20)
                        .overlay(
                            Image(systemName: "plus")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        )
                        .offset(y: 8)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Like Button
            VStack(spacing: 4) {
                Button(action: { reel.toggleLike() }) {
                    Image(systemName: reel.isLiked ? "heart.fill" : "heart")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(reel.isLiked ? .red : .white)
                        .scaleEffect(reel.isLiked ? 1.2 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: reel.isLiked)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(formatCount(reel.likes))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Comment Button
            VStack(spacing: 4) {
                Button(action: { showingComments = true }) {
                    Image(systemName: "bubble.right.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(.white)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(formatCount(reel.comments))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Share Button
            VStack(spacing: 4) {
                Button(action: { showingShareSheet = true }) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(.white)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(formatCount(reel.shares))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Remix/Duet Button
            VStack(spacing: 4) {
                Button(action: {}) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(.white)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(formatCount(reel.remixes))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Save Button
            Button(action: { reel.toggleSave() }) {
                Image(systemName: reel.isSaved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(reel.isSaved ? .yellow : .white)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Audio/Music Button (rotating disc)
            if let audio = reel.audio {
                Button(action: {}) {
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.4))
                            .frame(width: 40, height: 40)
                        
                        if let albumArt = audio.albumArt {
                            AsyncImage(url: URL(string: albumArt)) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Image(albumArt)
                                    .resizable()
                                    .scaledToFill()
                            }
                            .frame(width: 32, height: 32)
                            .clipShape(Circle())
                        } else {
                            Image(systemName: "music.note")
                                .foregroundColor(.white)
                        }
                    }
                    .rotationEffect(.degrees(isPlaying ? 360 : 0))
                    .animation(
                        isPlaying ?
                        .linear(duration: 3).repeatForever(autoreverses: false) :
                        .default,
                        value: isPlaying
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Bottom Info
    private var reelBottomInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author Info
            HStack(spacing: 8) {
                Text("@\(reel.authorUsername)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                if reel.authorIsVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                }
                
                Button(action: {}) {
                    Text("Follow")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.red)
                        .clipShape(Capsule())
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Caption
            if !reel.caption.isEmpty {
                Text(reel.caption)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .lineLimit(2)
            }
            
            // Audio Info
            if let audio = reel.audio {
                HStack(spacing: 6) {
                    Image(systemName: "music.note")
                        .font(.system(size: 12))
                    
                    Text("\(audio.artist) • \(audio.title)")
                        .font(.system(size: 14, weight: .medium))
                        .lineLimit(1)
                }
                .foregroundColor(.white)
            }
            
            // Hashtags
            if !reel.hashtags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(reel.hashtags, id: \.self) { hashtag in
                            Button(action: {}) {
                                Text("#\(hashtag)")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.white.opacity(0.2))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Helper
    private func formatCount(_ count: Int) -> String {
        if count >= 1_000_000 {
            return String(format: "%.1fM", Double(count) / 1_000_000)
        } else if count >= 1_000 {
            return String(format: "%.1fK", Double(count) / 1_000)
        } else {
            return "\(count)"
        }
    }
}

// MARK: - Reels ViewModel
@MainActor
class ReelsViewModel: ObservableObject {
    @Published var reels: [Reel] = []
    @Published var isLoading = false
    
    init() {
        loadReels()
    }
    
    func loadReels() {
        reels = Reel.mockReels
    }
    
    func loadMoreReels() {
        guard !isLoading else { return }
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let moreReels = Reel.mockReels.shuffled().prefix(3)
            self.reels.append(contentsOf: moreReels)
            self.isLoading = false
        }
    }
    
    func trackView(for reel: Reel) {
        reel.incrementViews()
    }
}

// MARK: - Reel Comments View
struct ReelCommentsView: View {
    @ObservedObject var reel: Reel
    @Environment(\.dismiss) private var dismiss
    @State private var newComment = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Comments List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(0..<10) { index in
                            CommentRow(index: index)
                        }
                    }
                    .padding(20)
                }
                
                Divider()
                
                // Comment Input
                HStack(spacing: 12) {
                    Image("user-profile-image")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 32, height: 32)
                        .clipShape(Circle())
                    
                    HStack(spacing: 8) {
                        TextField("Add a comment...", text: $newComment, axis: .vertical)
                            .textFieldStyle(PlainTextFieldStyle())
                            .focused($isTextFieldFocused)
                            .lineLimit(1...4)
                        
                        if !newComment.isEmpty {
                            Button(action: {
                                submitComment()
                            }) {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())
                }
                .padding(16)
                .background(Color(.systemBackground))
            }
            .navigationTitle("Comments (\(reel.comments))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func submitComment() {
        guard !newComment.isEmpty else { return }
        reel.comments += 1
        newComment = ""
        isTextFieldFocused = false
    }
}

struct CommentRow: View {
    let index: Int
    @State private var isLiked = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image("friend_profile\(index % 5 + 1)")
                .resizable()
                .scaledToFill()
                .frame(width: 36, height: 36)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("user\(index + 1)")
                        .font(.system(size: 14, weight: .semibold))
                    
                    Text("2h")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Button(action: { isLiked.toggle() }) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 16))
                            .foregroundColor(isLiked ? .red : .secondary)
                    }
                }
                
                Text("This is amazing! 🔥")
                    .font(.system(size: 15))
                
                HStack(spacing: 16) {
                    Button(action: {}) {
                        Text("Reply")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    if isLiked {
                        Text("1 like")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}

// MARK: - Reel Share View
struct ReelShareView: View {
    let reel: Reel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Quick Share Options
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        ShareOption(icon: "message.fill", title: "Message", color: .blue)
                        ShareOption(icon: "square.and.arrow.up", title: "Share", color: .green)
                        ShareOption(icon: "link", title: "Copy Link", color: .orange)
                        ShareOption(icon: "bookmark.fill", title: "Save", color: .purple)
                        ShareOption(icon: "person.2.fill", title: "Duet", color: .pink)
                        ShareOption(icon: "scissors", title: "Stitch", color: .cyan)
                    }
                    .padding(20)
                }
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

struct ShareOption: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        Button(action: {}) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
#if DEBUG
struct ReelsView_Previews: PreviewProvider {
    static var previews: some View {
        ReelsView()
            .environmentObject(ThemeManager.shared)
    }
}
#endif

