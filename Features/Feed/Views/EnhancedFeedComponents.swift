import SwiftUI

// MARK: - Enhanced Post Card with All Features
struct EnhancedPostCard: View {
    @ObservedObject var post: EnhancedFeedPost
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showingReactionPicker = false
    @State private var showingPrivacyMenu = false
    @State private var showingShareSheet = false
    @State private var showingComments = false
    @State private var showingBlueprint = false
    @State private var showingHypeMeter = false
    @State private var currentMediaIndex = 0
    @State private var bounceReactions: [BounceReaction] = []
    @State private var isDoubleTapped = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Post Header with Privacy Indicator
            enhancedPostHeader
                .padding(.horizontal, 16)
                .padding(.top, 16)
            
            // Content Section
            if !post.content.isEmpty {
                enhancedContentView
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
            }
            
            // Poll Section
            if let pollData = post.pollData {
                PollView(poll: Binding(
                    get: { pollData },
                    set: { post.pollData = $0 }
                ), onVote: { optionId in
                    post.votePoll(optionId: optionId)
                })
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
            
            // Media Carousel (Multi-image/video support)
            if !post.mediaItems.isEmpty {
                mediaCarouselView
                    .padding(.top, 12)
                    .onTapGesture(count: 2) {
                        handleDoubleTap()
                    }
            }
            
            // Location Tag
            if let location = post.location {
                LocationTagView(location: location)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
            }
            
            // Link Preview
            if let linkPreview = post.linkPreviews.first {
                LinkPreviewCard(preview: linkPreview)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
            }
            
            // Unique Features Row
            uniqueFeaturesRow
                .padding(.horizontal, 16)
                .padding(.top, 12)
            
            // Reactions Summary (Facebook-style)
            if post.totalReactions > 0 {
                reactionsSummaryView
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
            }
            
            Divider()
                .padding(.horizontal, 16)
                .padding(.top, 8)
            
            // Action Buttons with Reactions
            enhancedActionsBar
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            
            // Bounce Reactions Overlay
            bounceReactionsOverlay
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(themeManager.cardBackground)
                .shadow(color: themeManager.shadow, radius: 12, x: 0, y: 4)
        )
        .overlay(
            // Double Tap Heart Animation
            doubleTapHeartAnimation
        )
        .sheet(isPresented: $showingComments) {
            EnhancedCommentsView(post: post)
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareOptionsView(post: post)
        }
        .sheet(isPresented: $showingBlueprint) {
            BlueprintView(postId: post.id)
        }
        .sheet(isPresented: $showingHypeMeter) {
            HypeMeterView(postId: post.id)
        }
    }
    
    // MARK: - Enhanced Post Header
    private var enhancedPostHeader: some View {
        HStack(spacing: 12) {
            // Profile Image with Aura Ring
            ZStack {
                // Aura Ring Animation
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [.purple, .pink, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.5
                    )
                    .frame(width: 52, height: 52)
                
                AsyncImage(url: URL(string: post.authorImageURL)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Image(post.authorImageURL)
                        .resizable()
                        .scaledToFill()
                }
                .frame(width: 48, height: 48)
                .clipShape(Circle())
                
                if post.authorIsVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                        .background(Circle().fill(Color.white))
                        .offset(x: 18, y: 18)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(post.authorName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                    
                    // Collaborators
                    if !post.collaborators.isEmpty {
                        Text("& \(post.collaborators.count) others")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(themeManager.secondaryText)
                    }
                }
                
                HStack(spacing: 8) {
                    Text(post.timestamp, style: .relative)
                        .font(.system(size: 13))
                        .foregroundColor(themeManager.secondaryText)
                    
                    Circle()
                        .fill(themeManager.secondaryText)
                        .frame(width: 3, height: 3)
                    
                    // Privacy Indicator
                    HStack(spacing: 4) {
                        Image(systemName: post.privacy.icon)
                            .font(.system(size: 11))
                        Text(post.privacy.rawValue)
                            .font(.system(size: 13))
                    }
                    .foregroundColor(themeManager.secondaryText)
                    
                    // Location indicator if present
                    if post.location != nil {
                        Circle()
                            .fill(themeManager.secondaryText)
                            .frame(width: 3, height: 3)
                        
                        Image(systemName: "location.fill")
                            .font(.system(size: 11))
                            .foregroundColor(themeManager.secondaryText)
                    }
                }
            }
            
            Spacer()
            
            // More Options Menu
            Menu {
                if post.authorId == "currentUser" {
                    Button(action: { showingBlueprint = true }) {
                        Label("Show Blueprint", systemImage: "wrench.and.screwdriver")
                    }
                }
                
                Button(action: {}) {
                    Label("Save Post", systemImage: post.isSaved ? "bookmark.fill" : "bookmark")
                }
                
                Button(action: {}) {
                    Label("Copy Link", systemImage: "link")
                }
                
                Button(action: {}) {
                    Label("Not Interested", systemImage: "eye.slash")
                }
                
                Button(role: .destructive, action: {}) {
                    Label("Report Post", systemImage: "exclamationmark.triangle")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(themeManager.text)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(themeManager.background))
            }
        }
    }
    
    // MARK: - Enhanced Content View with Mentions & Hashtags
    private var enhancedContentView: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Rich Text with Mentions and Hashtags
            Text(attributedContent)
                .font(.system(size: 16))
                .lineSpacing(4)
            
            // Edited Indicator
            if post.editedAt != nil {
                Text("(edited)")
                    .font(.system(size: 12))
                    .foregroundColor(themeManager.secondaryText)
            }
        }
    }
    
    private var attributedContent: AttributedString {
        var result = AttributedString(post.content)
        
        // Highlight mentions in blue
        for mention in post.mentions {
            let range = mention.range
            if let swiftRange = Range(range, in: post.content) {
                let start = AttributedString.Index(swiftRange.lowerBound, within: result)
                let end = AttributedString.Index(swiftRange.upperBound, within: result)
                if let start = start, let end = end {
                    result[start..<end].foregroundColor = .blue
                    result[start..<end].font = .system(size: 16, weight: .semibold)
                }
            }
        }
        
        // Highlight hashtags in blue
        for hashtag in post.hashtags {
            let range = hashtag.range
            if let swiftRange = Range(range, in: post.content) {
                let start = AttributedString.Index(swiftRange.lowerBound, within: result)
                let end = AttributedString.Index(swiftRange.upperBound, within: result)
                if let start = start, let end = end {
                    result[start..<end].foregroundColor = .blue
                    result[start..<end].font = .system(size: 16, weight: .medium)
                }
            }
        }
        
        return result
    }
    
    // MARK: - Media Carousel
    private var mediaCarouselView: some View {
        TabView(selection: $currentMediaIndex) {
            ForEach(Array(post.mediaItems.enumerated()), id: \.element.id) { index, item in
                Group {
                    if item.type == .image {
                        AsyncImage(url: URL(string: item.url)) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Image(item.url)
                                .resizable()
                                .scaledToFill()
                        }
                    } else {
                        VideoPlayerView(url: item.url)
                    }
                }
                .frame(height: 400)
                .clipped()
                .tag(index)
            }
        }
        .frame(height: 400)
        .tabViewStyle(.page(indexDisplayMode: post.mediaItems.count > 1 ? .always : .never))
        .overlay(
            // Media Counter
            VStack {
                if post.mediaItems.count > 1 {
                    HStack {
                        Spacer()
                        Text("\(currentMediaIndex + 1)/\(post.mediaItems.count)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Capsule())
                            .padding(16)
                    }
                }
                Spacer()
            }
        )
    }
    
    // MARK: - Unique Features Row
    private var uniqueFeaturesRow: some View {
        HStack(spacing: 12) {
            // Hype Meter Button
            Button(action: { showingHypeMeter = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 12))
                    Text("Hype: 84%")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(.orange)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.orange.opacity(0.1))
                .clipShape(Capsule())
            }
            
            // Vibe Tag
            HStack(spacing: 4) {
                Text("🔥")
                    .font(.system(size: 12))
                Text("Hype")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(themeManager.text)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing)
                    .opacity(0.1)
            )
            .clipShape(Capsule())
            
            Spacer()
            
            // Post Insights (if user's own post)
            if post.authorId == "currentUser" {
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill")
                        .font(.system(size: 12))
                    Text("\(post.insights.views)")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(themeManager.secondaryText)
            }
        }
    }
    
    // MARK: - Reactions Summary
    private var reactionsSummaryView: some View {
        HStack(spacing: 8) {
            // Top 3 reaction types
            HStack(spacing: -8) {
                ForEach(topReactionTypes, id: \.self) { reactionType in
                    ZStack {
                        Circle()
                            .fill(reactionType.color)
                            .frame(width: 24, height: 24)
                        
                        Text(reactionType.emoji)
                            .font(.system(size: 12))
                    }
                }
            }
            
            Text("\(post.totalReactions)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(themeManager.secondaryText)
            
            Spacer()
            
            // Comments & Shares
            HStack(spacing: 16) {
                if post.commentCount > 0 {
                    Button(action: { showingComments = true }) {
                        Text("\(post.commentCount) comments")
                            .font(.system(size: 14))
                            .foregroundColor(themeManager.secondaryText)
                    }
                }
                
                if post.shareCount > 0 {
                    Text("\(post.shareCount) shares")
                        .font(.system(size: 14))
                        .foregroundColor(themeManager.secondaryText)
                }
            }
        }
    }
    
    private var topReactionTypes: [ReactionType] {
        post.reactionCounts
            .sorted { $0.value > $1.value }
            .prefix(3)
            .map { $0.key }
    }
    
    // MARK: - Enhanced Actions Bar
    private var enhancedActionsBar: some View {
        HStack(spacing: 0) {
            // React Button (Long press for reaction picker)
            Button(action: {
                if let userReaction = post.userReaction {
                    post.removeReaction(userReaction, userId: "currentUser")
                } else {
                    post.addReaction(.like, userId: "currentUser", userName: "You")
                }
            }) {
                HStack(spacing: 6) {
                    if let userReaction = post.userReaction {
                        Text(userReaction.emoji)
                            .font(.system(size: 20))
                        Text(userReaction.rawValue)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(userReaction.color)
                    } else {
                        Image(systemName: "hand.thumbsup")
                            .font(.system(size: 18))
                        Text("React")
                            .font(.system(size: 15, weight: .semibold))
                    }
                }
                .foregroundColor(post.userReaction != nil ? post.userReaction!.color : themeManager.secondaryText)
                .frame(maxWidth: .infinity)
            }
            .simultaneousGesture(
                LongPressGesture()
                    .onEnded { _ in
                        showingReactionPicker = true
                    }
            )
            
            // Comment Button
            Button(action: { showingComments = true }) {
                HStack(spacing: 6) {
                    Image(systemName: "bubble.left")
                        .font(.system(size: 18))
                    Text("Comment")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(themeManager.secondaryText)
                .frame(maxWidth: .infinity)
            }
            
            // Share Button (with Energy Transfer option)
            Button(action: { showingShareSheet = true }) {
                HStack(spacing: 6) {
                    Image(systemName: "paperplane")
                        .font(.system(size: 18))
                    Text("Share")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(themeManager.secondaryText)
                .frame(maxWidth: .infinity)
            }
            
            // Save Button
            Button(action: { post.toggleSave() }) {
                Image(systemName: post.isSaved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 18))
                    .foregroundColor(post.isSaved ? .blue : themeManager.secondaryText)
                    .frame(width: 44, height: 44)
            }
        }
        .popover(isPresented: $showingReactionPicker) {
            ReactionPickerView { reactionType in
                post.addReaction(reactionType, userId: "currentUser", userName: "You")
                showingReactionPicker = false
            }
            .presentationCompactAdaptation(.popover)
        }
    }
    
    // MARK: - Bounce Reactions Overlay
    private var bounceReactionsOverlay: some View {
        ZStack {
            ForEach(bounceReactions) { reaction in
                Text(reaction.type.rawValue)
                    .font(.system(size: 40))
                    .offset(y: -50)
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity),
                        removal: .opacity
                    ))
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: bounceReactions)
            }
        }
    }
    
    // MARK: - Double Tap Animation
    private var doubleTapHeartAnimation: some View {
        ZStack {
            if isDoubleTapped {
                Image(systemName: "heart.fill")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(.red)
                    .scaleEffect(isDoubleTapped ? 1.2 : 0.1)
                    .opacity(isDoubleTapped ? 0.8 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isDoubleTapped)
            }
        }
    }
    
    // MARK: - Helper Methods
    private func handleDoubleTap() {
        if post.userReaction != .love {
            post.addReaction(.love, userId: "currentUser", userName: "You")
        }
        
        withAnimation {
            isDoubleTapped = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation {
                isDoubleTapped = false
            }
        }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
    }
}

// MARK: - Reaction Picker View
struct ReactionPickerView: View {
    let onSelect: (ReactionType) -> Void
    @State private var selectedReaction: ReactionType?
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(ReactionType.allCases, id: \.self) { reactionType in
                Button(action: {
                    selectedReaction = reactionType
                    onSelect(reactionType)
                }) {
                    VStack(spacing: 4) {
                        Text(reactionType.emoji)
                            .font(.system(size: 32))
                            .scaleEffect(selectedReaction == reactionType ? 1.3 : 1.0)
                        
                        Text(reactionType.rawValue)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Poll View
struct PollView: View {
    @Binding var poll: PollData
    let onVote: (String) -> Void
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(poll.question)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color.primary)
            
            ForEach(poll.options) { option in
                PollOptionView(
                    option: option,
                    isSelected: poll.selectedOptionId == option.id,
                    hasVoted: poll.hasVoted,
                    onTap: { onVote(option.id) }
                )
            }
            
            HStack {
                Text("\(poll.totalVotes) votes")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let endDate = poll.endDate {
                    Text(endDate, style: .relative)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Poll Option View
struct PollOptionView: View {
    let option: PollOption
    let isSelected: Bool
    let hasVoted: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: {
            if !hasVoted {
                onTap()
            }
        }) {
            ZStack(alignment: .leading) {
                // Background bar showing percentage
                if hasVoted {
                    GeometryReader { geometry in
                        Rectangle()
                            .fill(isSelected ? Color.blue.opacity(0.3) : Color.gray.opacity(0.2))
                            .frame(width: geometry.size.width * (option.percentage / 100))
                    }
                }
                
                HStack {
                    Text(option.text)
                        .font(.system(size: 15))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    if hasVoted {
                        HStack(spacing: 8) {
                            Text("\(Int(option.percentage))%")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .frame(height: 48)
        .background(hasVoted ? Color.clear : Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: hasVoted ? 0 : 1)
        )
        .disabled(hasVoted)
    }
}

// MARK: - Location Tag View
struct LocationTagView: View {
    let location: LocationData
    
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 6) {
                Image(systemName: "location.fill")
                    .font(.system(size: 12))
                Text(location.name)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(.blue)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.blue.opacity(0.1))
            .clipShape(Capsule())
        }
    }
}

// MARK: - Link Preview Card
struct LinkPreviewCard: View {
    let preview: LinkPreview
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        Button(action: {
            if let url = URL(string: preview.url) {
                UIApplication.shared.open(url)
            }
        }) {
            HStack(spacing: 12) {
                if let imageURL = preview.imageURL {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Image(imageURL)
                            .resizable()
                            .scaledToFill()
                    }
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    if let title = preview.title {
                        Text(title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(themeManager.text)
                            .lineLimit(2)
                    }
                    
                    if let description = preview.description {
                        Text(description)
                            .font(.system(size: 13))
                            .foregroundColor(themeManager.secondaryText)
                            .lineLimit(2)
                    }
                    
                    if let siteName = preview.siteName {
                        Text(siteName.uppercased())
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 14))
                    .foregroundColor(themeManager.secondaryText)
            }
            .padding(12)
            .background(themeManager.background)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Video Player View (Placeholder)
struct VideoPlayerView: View {
    let url: String
    
    var body: some View {
        ZStack {
            Color.black
            
            VStack {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                
                Text("Video Player")
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Placeholder Views (to be implemented)
struct EnhancedCommentsView: View {
    @ObservedObject var post: EnhancedFeedPost
    
    var body: some View {
        Text("Enhanced Comments View")
    }
}

struct ShareOptionsView: View {
    let post: EnhancedFeedPost
    
    var body: some View {
        Text("Share Options View")
    }
}

struct BlueprintView: View {
    let postId: String
    
    var body: some View {
        Text("Blueprint View")
    }
}

struct HypeMeterView: View {
    let postId: String
    
    var body: some View {
        Text("Hype Meter View")
    }
}

