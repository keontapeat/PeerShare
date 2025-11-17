import Foundation
import Combine
import SwiftUI

// MARK: - Post Type
public enum PostType: String, Codable {
    case photo
    case video
    case textOnly
    case poll
    case liveLocation
    case multiMedia
}

// MARK: - Post Privacy
public enum PostPrivacy: String, Codable, CaseIterable {
    case publicPost = "Public"
    case friendsOnly = "Friends Only"
    case closeFriends = "Close Friends"
    case customList = "Custom List"
    
    var icon: String {
        switch self {
        case .publicPost: return "globe"
        case .friendsOnly: return "person.2"
        case .closeFriends: return "star.fill"
        case .customList: return "list.bullet"
        }
    }
}

// MARK: - Reaction Type (Facebook-style)
public enum ReactionType: String, Codable, CaseIterable {
    case like = "Like"
    case love = "Love"
    case haha = "Haha"
    case wow = "Wow"
    case sad = "Sad"
    case angry = "Angry"
    
    var emoji: String {
        switch self {
        case .like: return "👍"
        case .love: return "❤️"
        case .haha: return "😂"
        case .wow: return "😮"
        case .sad: return "😢"
        case .angry: return "😠"
        }
    }
    
    var color: Color {
        switch self {
        case .like: return .blue
        case .love: return .red
        case .haha: return .orange
        case .wow: return .yellow
        case .sad: return .blue
        case .angry: return .red
        }
    }
}

// MARK: - Poll Option
public struct PollOption: Identifiable, Codable {
    public let id: String
    public let text: String
    public var votes: Int
    public var percentage: Double
    
    public init(id: String = UUID().uuidString, text: String, votes: Int = 0, percentage: Double = 0.0) {
        self.id = id
        self.text = text
        self.votes = votes
        self.percentage = percentage
    }
}

// MARK: - Poll Data
public struct PollData: Codable {
    public let question: String
    public var options: [PollOption]
    public var totalVotes: Int
    public let endDate: Date?
    public var hasVoted: Bool
    public var selectedOptionId: String?
    
    public init(question: String, options: [PollOption], totalVotes: Int = 0, endDate: Date? = nil, hasVoted: Bool = false, selectedOptionId: String? = nil) {
        self.question = question
        self.options = options
        self.totalVotes = totalVotes
        self.endDate = endDate
        self.hasVoted = hasVoted
        self.selectedOptionId = selectedOptionId
    }
}

// MARK: - Location Data
public struct LocationData: Codable {
    public let name: String
    public let latitude: Double
    public let longitude: Double
    public let address: String?
    
    public init(name: String, latitude: Double, longitude: Double, address: String? = nil) {
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
    }
}

// MARK: - Media Item Enhanced
public struct EnhancedMediaItem: Identifiable, Codable {
    public let id: String
    public let type: MediaType
    public let url: String
    public let thumbnailURL: String?
    public let duration: Double? // For videos
    public let width: Double?
    public let height: Double?
    
    public enum MediaType: String, Codable {
        case image
        case video
    }
    
    public init(id: String = UUID().uuidString, type: MediaType, url: String, thumbnailURL: String? = nil, duration: Double? = nil, width: Double? = nil, height: Double? = nil) {
        self.id = id
        self.type = type
        self.url = url
        self.thumbnailURL = thumbnailURL
        self.duration = duration
        self.width = width
        self.height = height
    }
}

// MARK: - Reaction
public struct Reaction: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let userName: String
    public let type: ReactionType
    public let timestamp: Date
    
    public init(id: String = UUID().uuidString, userId: String, userName: String, type: ReactionType, timestamp: Date = Date()) {
        self.id = id
        self.userId = userId
        self.userName = userName
        self.type = type
        self.timestamp = timestamp
    }
}

// MARK: - Mention
public struct Mention: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let username: String
    public let range: NSRange
    
    public init(id: String = UUID().uuidString, userId: String, username: String, range: NSRange) {
        self.id = id
        self.userId = userId
        self.username = username
        self.range = range
    }
}

// MARK: - Hashtag
public struct Hashtag: Identifiable, Codable {
    public let id: String
    public let tag: String
    public let range: NSRange
    
    public init(id: String = UUID().uuidString, tag: String, range: NSRange) {
        self.id = id
        self.tag = tag
        self.range = range
    }
}

// MARK: - Link Preview
public struct LinkPreview: Codable {
    public let url: String
    public let title: String?
    public let description: String?
    public let imageURL: String?
    public let siteName: String?
    
    public init(url: String, title: String? = nil, description: String? = nil, imageURL: String? = nil, siteName: String? = nil) {
        self.url = url
        self.title = title
        self.description = description
        self.imageURL = imageURL
        self.siteName = siteName
    }
}

// MARK: - Post Insights
public struct PostInsights: Codable {
    public var views: Int
    public var reach: Int
    public var shares: Int
    public var saves: Int
    public var profileVisits: Int
    public var linkClicks: Int
    
    public init(views: Int = 0, reach: Int = 0, shares: Int = 0, saves: Int = 0, profileVisits: Int = 0, linkClicks: Int = 0) {
        self.views = views
        self.reach = reach
        self.shares = shares
        self.saves = saves
        self.profileVisits = profileVisits
        self.linkClicks = linkClicks
    }
}

// MARK: - Enhanced Comment
public struct EnhancedComment: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let userName: String
    public let userImageURL: String
    public let content: String
    public let timestamp: Date
    public var likes: Int
    public var reactions: [Reaction]
    public var replies: [EnhancedComment]
    public var isLiked: Bool
    public var isPinned: Bool
    
    public init(id: String = UUID().uuidString, userId: String, userName: String, userImageURL: String, content: String, timestamp: Date = Date(), likes: Int = 0, reactions: [Reaction] = [], replies: [EnhancedComment] = [], isLiked: Bool = false, isPinned: Bool = false) {
        self.id = id
        self.userId = userId
        self.userName = userName
        self.userImageURL = userImageURL
        self.content = content
        self.timestamp = timestamp
        self.likes = likes
        self.reactions = reactions
        self.replies = replies
        self.isLiked = isLiked
        self.isPinned = isPinned
    }
}

// MARK: - Enhanced Feed Post
public final class EnhancedFeedPost: Identifiable, ObservableObject, Codable {
    // Basic Info
    public let id: String
    public let authorId: String
    public let authorName: String
    public let authorUsername: String
    public let authorImageURL: String
    public var authorIsVerified: Bool
    
    // Content
    public var content: String
    public var type: PostType
    public var mediaItems: [EnhancedMediaItem]
    public var mentions: [Mention]
    public var hashtags: [Hashtag]
    public var linkPreviews: [LinkPreview]
    
    // Poll Data
    public var pollData: PollData?
    
    // Location
    public var location: LocationData?
    
    // Privacy & Settings
    public var privacy: PostPrivacy
    public var commentsDisabled: Bool
    public var sharingDisabled: Bool
    
    // Engagement
    @Published public var reactions: [Reaction]
    @Published public var reactionCounts: [ReactionType: Int]
    @Published public var totalReactions: Int
    @Published public var userReaction: ReactionType?
    @Published public var comments: [EnhancedComment]
    @Published public var commentCount: Int
    @Published public var shareCount: Int
    @Published public var saveCount: Int
    
    // Status
    @Published public var isSaved: Bool
    @Published public var isShared: Bool
    
    // Insights
    public var insights: PostInsights
    
    // Metadata
    public let timestamp: Date
    public var editedAt: Date?
    
    // Collaborators
    public var collaborators: [String] // User IDs
    
    // CodingKeys for Codable
    enum CodingKeys: String, CodingKey {
        case id, authorId, authorName, authorUsername, authorImageURL, authorIsVerified
        case content, type, mediaItems, mentions, hashtags, linkPreviews
        case pollData, location, privacy, commentsDisabled, sharingDisabled
        case reactions, reactionCounts, totalReactions, userReaction
        case comments, commentCount, shareCount, saveCount
        case isSaved, isShared, insights, timestamp, editedAt, collaborators
    }
    
    // MARK: - Init
    public init(
        id: String = UUID().uuidString,
        authorId: String,
        authorName: String,
        authorUsername: String,
        authorImageURL: String,
        authorIsVerified: Bool = false,
        content: String,
        type: PostType,
        mediaItems: [EnhancedMediaItem] = [],
        mentions: [Mention] = [],
        hashtags: [Hashtag] = [],
        linkPreviews: [LinkPreview] = [],
        pollData: PollData? = nil,
        location: LocationData? = nil,
        privacy: PostPrivacy = .publicPost,
        commentsDisabled: Bool = false,
        sharingDisabled: Bool = false,
        reactions: [Reaction] = [],
        reactionCounts: [ReactionType: Int] = [:],
        totalReactions: Int = 0,
        userReaction: ReactionType? = nil,
        comments: [EnhancedComment] = [],
        commentCount: Int = 0,
        shareCount: Int = 0,
        saveCount: Int = 0,
        isSaved: Bool = false,
        isShared: Bool = false,
        insights: PostInsights = PostInsights(),
        timestamp: Date = Date(),
        editedAt: Date? = nil,
        collaborators: [String] = []
    ) {
        self.id = id
        self.authorId = authorId
        self.authorName = authorName
        self.authorUsername = authorUsername
        self.authorImageURL = authorImageURL
        self.authorIsVerified = authorIsVerified
        self.content = content
        self.type = type
        self.mediaItems = mediaItems
        self.mentions = mentions
        self.hashtags = hashtags
        self.linkPreviews = linkPreviews
        self.pollData = pollData
        self.location = location
        self.privacy = privacy
        self.commentsDisabled = commentsDisabled
        self.sharingDisabled = sharingDisabled
        self.reactions = reactions
        self.reactionCounts = reactionCounts
        self.totalReactions = totalReactions
        self.userReaction = userReaction
        self.comments = comments
        self.commentCount = commentCount
        self.shareCount = shareCount
        self.saveCount = saveCount
        self.isSaved = isSaved
        self.isShared = isShared
        self.insights = insights
        self.timestamp = timestamp
        self.editedAt = editedAt
        self.collaborators = collaborators
    }
    
    // MARK: - Codable
    public required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        authorId = try container.decode(String.self, forKey: .authorId)
        authorName = try container.decode(String.self, forKey: .authorName)
        authorUsername = try container.decode(String.self, forKey: .authorUsername)
        authorImageURL = try container.decode(String.self, forKey: .authorImageURL)
        authorIsVerified = try container.decode(Bool.self, forKey: .authorIsVerified)
        content = try container.decode(String.self, forKey: .content)
        type = try container.decode(PostType.self, forKey: .type)
        mediaItems = try container.decode([EnhancedMediaItem].self, forKey: .mediaItems)
        mentions = try container.decode([Mention].self, forKey: .mentions)
        hashtags = try container.decode([Hashtag].self, forKey: .hashtags)
        linkPreviews = try container.decode([LinkPreview].self, forKey: .linkPreviews)
        pollData = try container.decodeIfPresent(PollData.self, forKey: .pollData)
        location = try container.decodeIfPresent(LocationData.self, forKey: .location)
        privacy = try container.decode(PostPrivacy.self, forKey: .privacy)
        commentsDisabled = try container.decode(Bool.self, forKey: .commentsDisabled)
        sharingDisabled = try container.decode(Bool.self, forKey: .sharingDisabled)
        reactions = try container.decode([Reaction].self, forKey: .reactions)
        reactionCounts = try container.decode([ReactionType: Int].self, forKey: .reactionCounts)
        totalReactions = try container.decode(Int.self, forKey: .totalReactions)
        userReaction = try container.decodeIfPresent(ReactionType.self, forKey: .userReaction)
        comments = try container.decode([EnhancedComment].self, forKey: .comments)
        commentCount = try container.decode(Int.self, forKey: .commentCount)
        shareCount = try container.decode(Int.self, forKey: .shareCount)
        saveCount = try container.decode(Int.self, forKey: .saveCount)
        isSaved = try container.decode(Bool.self, forKey: .isSaved)
        isShared = try container.decode(Bool.self, forKey: .isShared)
        insights = try container.decode(PostInsights.self, forKey: .insights)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        editedAt = try container.decodeIfPresent(Date.self, forKey: .editedAt)
        collaborators = try container.decode([String].self, forKey: .collaborators)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(authorId, forKey: .authorId)
        try container.encode(authorName, forKey: .authorName)
        try container.encode(authorUsername, forKey: .authorUsername)
        try container.encode(authorImageURL, forKey: .authorImageURL)
        try container.encode(authorIsVerified, forKey: .authorIsVerified)
        try container.encode(content, forKey: .content)
        try container.encode(type, forKey: .type)
        try container.encode(mediaItems, forKey: .mediaItems)
        try container.encode(mentions, forKey: .mentions)
        try container.encode(hashtags, forKey: .hashtags)
        try container.encode(linkPreviews, forKey: .linkPreviews)
        try container.encodeIfPresent(pollData, forKey: .pollData)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encode(privacy, forKey: .privacy)
        try container.encode(commentsDisabled, forKey: .commentsDisabled)
        try container.encode(sharingDisabled, forKey: .sharingDisabled)
        try container.encode(reactions, forKey: .reactions)
        try container.encode(reactionCounts, forKey: .reactionCounts)
        try container.encode(totalReactions, forKey: .totalReactions)
        try container.encodeIfPresent(userReaction, forKey: .userReaction)
        try container.encode(comments, forKey: .comments)
        try container.encode(commentCount, forKey: .commentCount)
        try container.encode(shareCount, forKey: .shareCount)
        try container.encode(saveCount, forKey: .saveCount)
        try container.encode(isSaved, forKey: .isSaved)
        try container.encode(isShared, forKey: .isShared)
        try container.encode(insights, forKey: .insights)
        try container.encode(timestamp, forKey: .timestamp)
        try container.encodeIfPresent(editedAt, forKey: .editedAt)
        try container.encode(collaborators, forKey: .collaborators)
    }
    
    // MARK: - Methods
    public func addReaction(_ type: ReactionType, userId: String, userName: String) {
        // Remove existing reaction if any
        if let existingReaction = userReaction {
            removeReaction(existingReaction, userId: userId)
        }
        
        let reaction = Reaction(userId: userId, userName: userName, type: type)
        reactions.append(reaction)
        userReaction = type
        reactionCounts[type, default: 0] += 1
        totalReactions += 1
    }
    
    public func removeReaction(_ type: ReactionType, userId: String) {
        reactions.removeAll { $0.userId == userId && $0.type == type }
        reactionCounts[type, default: 0] -= 1
        if reactionCounts[type, default: 0] <= 0 {
            reactionCounts.removeValue(forKey: type)
        }
        totalReactions = max(0, totalReactions - 1)
        if userReaction == type {
            userReaction = nil
        }
    }
    
    public func toggleSave() {
        isSaved.toggle()
        saveCount += isSaved ? 1 : -1
    }
    
    public func addComment(_ comment: EnhancedComment) {
        comments.append(comment)
        commentCount += 1
    }
    
    public func incrementShare() {
        shareCount += 1
        isShared = true
    }
    
    public func votePoll(optionId: String) {
        guard var poll = pollData, !poll.hasVoted else { return }
        
        if let index = poll.options.firstIndex(where: { $0.id == optionId }) {
            poll.options[index].votes += 1
            poll.totalVotes += 1
            poll.hasVoted = true
            poll.selectedOptionId = optionId
            
            // Update percentages
            for i in 0..<poll.options.count {
                poll.options[i].percentage = Double(poll.options[i].votes) / Double(poll.totalVotes) * 100.0
            }
            
            pollData = poll
        }
    }
}

// MARK: - Mock Data
extension EnhancedFeedPost {
    public static var mockPosts: [EnhancedFeedPost] {
        [
            // Multi-image post
            EnhancedFeedPost(
                authorId: "user1",
                authorName: "Shot By Keonta",
                authorUsername: "sbkeonta_",
                authorImageURL: "user-profile-image",
                authorIsVerified: true,
                content: "Amazing day at the shoot! 📸✨ Check out these behind-the-scenes moments. #Photography #BTS",
                type: .multiMedia,
                mediaItems: [
                    EnhancedMediaItem(type: .image, url: "friend_post"),
                    EnhancedMediaItem(type: .image, url: "friend_post2"),
                    EnhancedMediaItem(type: .image, url: "friend_post3")
                ],
                hashtags: [
                    Hashtag(tag: "Photography", range: NSRange(location: 0, length: 0)),
                    Hashtag(tag: "BTS", range: NSRange(location: 0, length: 0))
                ],
                location: LocationData(name: "Flint, Michigan", latitude: 43.0125, longitude: -83.6875),
                totalReactions: 234,
                commentCount: 45,
                shareCount: 12,
                saveCount: 67,
                insights: PostInsights(views: 1523, reach: 1245, shares: 12, saves: 67, profileVisits: 34, linkClicks: 8)
            ),
            
            // Poll post
            EnhancedFeedPost(
                authorId: "user2",
                authorName: "scatzripky6",
                authorUsername: "scatzripky6",
                authorImageURL: "friend_profile",
                content: "What's your favorite type of content?",
                type: .poll,
                pollData: PollData(
                    question: "What's your favorite type of content?",
                    options: [
                        PollOption(text: "Photos", votes: 45, percentage: 35.0),
                        PollOption(text: "Videos", votes: 63, percentage: 49.0),
                        PollOption(text: "Stories", votes: 21, percentage: 16.0)
                    ],
                    totalVotes: 129,
                    endDate: Date().addingTimeInterval(86400 * 2)
                ),
                totalReactions: 89,
                commentCount: 23
            ),
            
            // Text-only post
            EnhancedFeedPost(
                authorId: "user3",
                authorName: "Michael Blackson",
                authorUsername: "michael_blackson",
                authorImageURL: "michael-blackson-2",
                authorIsVerified: true,
                content: "Just finished an amazing collab! Can't wait to share it with you all. Big things coming! 🔥🎬 @sbkeonta_",
                type: .textOnly,
                mentions: [
                    Mention(userId: "user1", username: "sbkeonta_", range: NSRange(location: 0, length: 0))
                ],
                totalReactions: 456,
                commentCount: 89
            ),
            
            // Video post with link
            EnhancedFeedPost(
                authorId: "user4",
                authorName: "official.wayp",
                authorUsername: "official_wayp",
                authorImageURL: "friend_profile5",
                content: "New music video out now! Link in bio 🎵🔥",
                type: .video,
                mediaItems: [
                    EnhancedMediaItem(type: .video, url: "/Users/keonta/Downloads/AQO31ODAtSlKoDMv8pQDtw8T4d7Mgveo4h9qI-buQj4rGhHMMqxl0VYtzEfOXOnPRCsYaEoFN22Rgs6cHooXpCslfo2cIjHZazIssfQ.mp4", duration: 180)
                ],
                linkPreviews: [
                    LinkPreview(url: "https://music.apple.com", title: "RAGS 2 RICHES", description: "Official Music Video", imageURL: "friend_profile5")
                ],
                totalReactions: 789,
                commentCount: 156,
                shareCount: 234
            ),
            
            // Location post
            EnhancedFeedPost(
                authorId: "user5",
                authorName: "bopfrm2800",
                authorUsername: "bopfrm2800",
                authorImageURL: "friend_profile2",
                content: "Loving this view! 😍",
                type: .photo,
                mediaItems: [
                    EnhancedMediaItem(type: .image, url: "friend_post2")
                ],
                location: LocationData(name: "Downtown Flint", latitude: 43.0125, longitude: -83.6875, address: "123 Main St, Flint, MI"),
                totalReactions: 145,
                commentCount: 28
            )
        ]
    }
}

