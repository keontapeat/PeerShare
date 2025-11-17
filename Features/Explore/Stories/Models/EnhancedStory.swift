import Foundation
import SwiftUI
import AVFoundation

// MARK: - Enhanced Story Types
public enum StoryType: String, Codable, CaseIterable {
    case photo = "Photo"
    case video = "Video"
    case boomerang = "Boomerang"
    case text = "Text"
    case music = "Music"
    case poll = "Poll"
    case question = "Question"
    case quiz = "Quiz"
    case countdown = "Countdown"
    case link = "Link"
    case location = "Location"
    
    var icon: String {
        switch self {
        case .photo: return "photo.fill"
        case .video: return "video.fill"
        case .boomerang: return "repeat.circle.fill"
        case .text: return "textformat.size"
        case .music: return "music.note"
        case .poll: return "chart.bar.fill"
        case .question: return "questionmark.circle.fill"
        case .quiz: return "brain.head.profile"
        case .countdown: return "timer"
        case .link: return "link"
        case .location: return "location.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .photo: return .blue
        case .video: return .purple
        case .boomerang: return .orange
        case .text: return .pink
        case .music: return .green
        case .poll: return .red
        case .question: return .cyan
        case .quiz: return .yellow
        case .countdown: return .indigo
        case .link: return .blue
        case .location: return .red
        }
    }
}

// MARK: - Story Privacy Settings
public enum StoryPrivacy: String, Codable, CaseIterable, Equatable {
    case everyone = "Everyone"
    case friends = "Friends"
    case closeFriends = "Close Friends"
    case custom = "Custom List"
    case hideFrom = "Hide From"
    
    public var icon: String {
        switch self {
        case .everyone: return "globe"
        case .friends: return "person.2"
        case .closeFriends: return "star.fill"
        case .custom: return "list.bullet"
        case .hideFrom: return "eye.slash"
        }
    }
}

// MARK: - Story Filter/Effect
public struct StoryFilter: Identifiable, Codable {
    public let id: String
    public let name: String
    public let intensity: Double // 0-1
    public let type: FilterType
    
    public enum FilterType: String, Codable {
        case brightness
        case contrast
        case saturation
        case temperature
        case vignette
        case blur
        case vintage
        case grayscale
        case sepia
        case noir
    }
    
    public init(id: String = UUID().uuidString, name: String, intensity: Double = 1.0, type: FilterType) {
        self.id = id
        self.name = name
        self.intensity = intensity
        self.type = type
    }
}

// MARK: - Story Sticker
public struct StorySticker: Identifiable, Codable {
    public let id: String
    public let type: StickerType
    public var position: CGPoint
    public var rotation: Double
    public var scale: Double
    public var content: String?
    
    public enum StickerType: String, Codable {
        case emoji
        case gif
        case mention
        case location
        case hashtag
        case poll
        case question
        case countdown
        case music
        case temperature
        case time
        case custom
    }
    
    public init(id: String = UUID().uuidString, type: StickerType, position: CGPoint = .zero, rotation: Double = 0, scale: Double = 1.0, content: String? = nil) {
        self.id = id
        self.type = type
        self.position = position
        self.rotation = rotation
        self.scale = scale
        self.content = content
    }
}

// MARK: - Story Text Element
public struct StoryTextElement: Identifiable, Codable {
    public let id: String
    public var text: String
    public var position: CGPoint
    public var rotation: Double
    public var scale: Double
    public var font: StoryFont
    public var textColor: CodableColor
    public var backgroundColor: CodableColor?
    public var alignment: CodableTextAlignment
    public var animation: TextAnimation?
    
    public enum StoryFont: String, Codable {
        case classic = "Classic"
        case modern = "Modern"
        case neon = "Neon"
        case typewriter = "Typewriter"
        case strong = "Strong"
        case elegant = "Elegant"
    }
    
    public enum TextAnimation: String, Codable {
        case fade
        case slide
        case bounce
        case typewriter
        case zoom
    }
    
    public init(id: String = UUID().uuidString, text: String, position: CGPoint = .zero, rotation: Double = 0, scale: Double = 1.0, font: StoryFont = .classic, textColor: CodableColor = CodableColor(.white), backgroundColor: CodableColor? = nil, alignment: CodableTextAlignment = .center, animation: TextAnimation? = nil) {
        self.id = id
        self.text = text
        self.position = position
        self.rotation = rotation
        self.scale = scale
        self.font = font
        self.textColor = textColor
        self.backgroundColor = backgroundColor
        self.alignment = alignment
        self.animation = animation
    }
}

// MARK: - Codable Text Alignment Helper
public enum CodableTextAlignment: String, Codable {
    case leading
    case center
    case trailing
    
    public var textAlignment: TextAlignment {
        switch self {
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
    }
}

// MARK: - Story Drawing
public struct StoryDrawing: Identifiable, Codable {
    public let id: String
    public var paths: [DrawingPath]
    
    public struct DrawingPath: Identifiable, Codable {
        public let id: String
        public let points: [CGPoint]
        public let color: CodableColor
        public let lineWidth: Double
        public let opacity: Double
        
        public init(id: String = UUID().uuidString, points: [CGPoint], color: CodableColor, lineWidth: Double = 3.0, opacity: Double = 1.0) {
            self.id = id
            self.points = points
            self.color = color
            self.lineWidth = lineWidth
            self.opacity = opacity
        }
    }
    
    public init(id: String = UUID().uuidString, paths: [DrawingPath] = []) {
        self.id = id
        self.paths = paths
    }
}

// MARK: - Story Music
public struct StoryMusic: Codable {
    public let songId: String
    public let title: String
    public let artist: String
    public let albumArt: String?
    public let startTime: Double // seconds
    public let duration: Double // seconds
    
    public init(songId: String, title: String, artist: String, albumArt: String? = nil, startTime: Double = 0, duration: Double = 15) {
        self.songId = songId
        self.title = title
        self.artist = artist
        self.albumArt = albumArt
        self.startTime = startTime
        self.duration = duration
    }
}

// MARK: - Story Poll
public struct StoryPoll: Codable {
    public let question: String
    public var options: [PollOption]
    public var totalVotes: Int
    public var userVote: String? // Option ID
    
    public struct PollOption: Identifiable, Codable {
        public let id: String
        public let text: String
        public var votes: Int
        public var percentage: Double
        
        public init(id: String = UUID().uuidString, text: String, votes: Int = 0, percentage: Double = 0) {
            self.id = id
            self.text = text
            self.votes = votes
            self.percentage = percentage
        }
    }
    
    public init(question: String, options: [PollOption], totalVotes: Int = 0, userVote: String? = nil) {
        self.question = question
        self.options = options
        self.totalVotes = totalVotes
        self.userVote = userVote
    }
}

// MARK: - Story Question
public struct StoryQuestion: Codable {
    public let question: String
    public var responses: [QuestionResponse]
    public var userResponse: String?
    
    public struct QuestionResponse: Identifiable, Codable {
        public let id: String
        public let userId: String
        public let username: String
        public let response: String
        public let timestamp: Date
        
        public init(id: String = UUID().uuidString, userId: String, username: String, response: String, timestamp: Date = Date()) {
            self.id = id
            self.userId = userId
            self.username = username
            self.response = response
            self.timestamp = timestamp
        }
    }
    
    public init(question: String, responses: [QuestionResponse] = [], userResponse: String? = nil) {
        self.question = question
        self.responses = responses
        self.userResponse = userResponse
    }
}

// MARK: - Story Quiz
public struct StoryQuiz: Codable {
    public let question: String
    public var options: [QuizOption]
    public let correctAnswer: String // Option ID
    public var userAnswer: String?
    public var hasAnswered: Bool
    
    public struct QuizOption: Identifiable, Codable {
        public let id: String
        public let text: String
        public var selectedCount: Int
        
        public init(id: String = UUID().uuidString, text: String, selectedCount: Int = 0) {
            self.id = id
            self.text = text
            self.selectedCount = selectedCount
        }
    }
    
    public init(question: String, options: [QuizOption], correctAnswer: String, userAnswer: String? = nil, hasAnswered: Bool = false) {
        self.question = question
        self.options = options
        self.correctAnswer = correctAnswer
        self.userAnswer = userAnswer
        self.hasAnswered = hasAnswered
    }
}

// MARK: - Story Countdown
public struct StoryCountdown: Codable {
    public let title: String
    public let endDate: Date
    public let color: CodableColor
    public var isOver: Bool {
        return Date() >= endDate
    }
    
    public var timeRemaining: String {
        let interval = endDate.timeIntervalSince(Date())
        if interval <= 0 { return "Ended" }
        
        let days = Int(interval) / 86400
        let hours = (Int(interval) % 86400) / 3600
        let minutes = (Int(interval) % 3600) / 60
        
        if days > 0 {
            return "\(days)d \(hours)h"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    public init(title: String, endDate: Date, color: CodableColor = CodableColor(.blue)) {
        self.title = title
        self.endDate = endDate
        self.color = color
    }
}

// MARK: - Story Viewer
public struct StoryViewer: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let username: String
    public let viewedAt: Date
    
    public init(id: String = UUID().uuidString, userId: String, username: String, viewedAt: Date = Date()) {
        self.id = id
        self.userId = userId
        self.username = username
        self.viewedAt = viewedAt
    }
}

// MARK: - Story Reply
public struct StoryReply: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let username: String
    public let userImageURL: String
    public var content: String
    public let timestamp: Date
    public var reactionType: String? // Emoji reaction
    
    public init(id: String = UUID().uuidString, userId: String, username: String, userImageURL: String, content: String, timestamp: Date = Date(), reactionType: String? = nil) {
        self.id = id
        self.userId = userId
        self.username = username
        self.userImageURL = userImageURL
        self.content = content
        self.timestamp = timestamp
        self.reactionType = reactionType
    }
}

// MARK: - Story Insights
public struct StoryInsights: Codable {
    public var views: Int
    public var uniqueViewers: Int
    public var exits: Int
    public var tapsForward: Int
    public var tapsBack: Int
    public var replies: Int
    public var shares: Int
    public var screenshots: Int
    public var averageWatchTime: Double // seconds
    public var completionRate: Double // percentage
    
    public init(views: Int = 0, uniqueViewers: Int = 0, exits: Int = 0, tapsForward: Int = 0, tapsBack: Int = 0, replies: Int = 0, shares: Int = 0, screenshots: Int = 0, averageWatchTime: Double = 0, completionRate: Double = 0) {
        self.views = views
        self.uniqueViewers = uniqueViewers
        self.exits = exits
        self.tapsForward = tapsForward
        self.tapsBack = tapsBack
        self.replies = replies
        self.shares = shares
        self.screenshots = screenshots
        self.averageWatchTime = averageWatchTime
        self.completionRate = completionRate
    }
}

// MARK: - Enhanced Story
public final class EnhancedStory: Identifiable, ObservableObject, Codable {
    // Basic Info
    public let id: String
    public let authorId: String
    public let authorName: String
    public let authorUsername: String
    public let authorImageURL: String
    public var authorIsVerified: Bool
    
    // Story Content
    public var type: StoryType
    public var mediaURL: String?
    public var thumbnailURL: String?
    public var duration: Double // For video/boomerang
    
    // Editing Elements
    public var filters: [StoryFilter]
    public var stickers: [StorySticker]
    public var textElements: [StoryTextElement]
    public var drawings: [StoryDrawing]
    public var backgroundColor: CodableColor?
    
    // Interactive Elements
    public var music: StoryMusic?
    public var poll: StoryPoll?
    public var question: StoryQuestion?
    public var quiz: StoryQuiz?
    public var countdown: StoryCountdown?
    public var linkURL: String?
    public var location: LocationData?
    
    // Privacy & Settings
    public var privacy: StoryPrivacy
    public var allowReplies: Bool
    public var allowSharing: Bool
    public var allowScreenshots: Bool
    public var hiddenFrom: [String] // User IDs
    public var customListIds: [String]
    
    // Engagement
    @Published public var views: [StoryViewer]
    @Published public var replies: [StoryReply]
    @Published public var reactions: [String: Int] // Emoji: Count
    
    // Insights
    public var insights: StoryInsights
    
    // Metadata
    public let createdAt: Date
    public var expiresAt: Date
    public var isExpired: Bool {
        return Date() >= expiresAt
    }
    
    // Highlight
    public var isInHighlight: Bool
    public var highlightId: String?
    
    // CodingKeys for Codable
    enum CodingKeys: String, CodingKey {
        case id, authorId, authorName, authorUsername, authorImageURL, authorIsVerified
        case type, mediaURL, thumbnailURL, duration
        case filters, stickers, textElements, drawings, backgroundColor
        case music, poll, question, quiz, countdown, linkURL, location
        case privacy, allowReplies, allowSharing, allowScreenshots, hiddenFrom, customListIds
        case views, replies, reactions, insights
        case createdAt, expiresAt, isInHighlight, highlightId
    }
    
    // MARK: - Init
    public init(
        id: String = UUID().uuidString,
        authorId: String,
        authorName: String,
        authorUsername: String,
        authorImageURL: String,
        authorIsVerified: Bool = false,
        type: StoryType,
        mediaURL: String? = nil,
        thumbnailURL: String? = nil,
        duration: Double = 5.0,
        filters: [StoryFilter] = [],
        stickers: [StorySticker] = [],
        textElements: [StoryTextElement] = [],
        drawings: [StoryDrawing] = [],
        backgroundColor: CodableColor? = nil,
        music: StoryMusic? = nil,
        poll: StoryPoll? = nil,
        question: StoryQuestion? = nil,
        quiz: StoryQuiz? = nil,
        countdown: StoryCountdown? = nil,
        linkURL: String? = nil,
        location: LocationData? = nil,
        privacy: StoryPrivacy = .everyone,
        allowReplies: Bool = true,
        allowSharing: Bool = true,
        allowScreenshots: Bool = true,
        hiddenFrom: [String] = [],
        customListIds: [String] = [],
        views: [StoryViewer] = [],
        replies: [StoryReply] = [],
        reactions: [String: Int] = [:],
        insights: StoryInsights = StoryInsights(),
        createdAt: Date = Date(),
        expiresAt: Date = Date().addingTimeInterval(86400),
        isInHighlight: Bool = false,
        highlightId: String? = nil
    ) {
        self.id = id
        self.authorId = authorId
        self.authorName = authorName
        self.authorUsername = authorUsername
        self.authorImageURL = authorImageURL
        self.authorIsVerified = authorIsVerified
        self.type = type
        self.mediaURL = mediaURL
        self.thumbnailURL = thumbnailURL
        self.duration = duration
        self.filters = filters
        self.stickers = stickers
        self.textElements = textElements
        self.drawings = drawings
        self.backgroundColor = backgroundColor
        self.music = music
        self.poll = poll
        self.question = question
        self.quiz = quiz
        self.countdown = countdown
        self.linkURL = linkURL
        self.location = location
        self.privacy = privacy
        self.allowReplies = allowReplies
        self.allowSharing = allowSharing
        self.allowScreenshots = allowScreenshots
        self.hiddenFrom = hiddenFrom
        self.customListIds = customListIds
        self.views = views
        self.replies = replies
        self.reactions = reactions
        self.insights = insights
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.isInHighlight = isInHighlight
        self.highlightId = highlightId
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
        type = try container.decode(StoryType.self, forKey: .type)
        mediaURL = try container.decodeIfPresent(String.self, forKey: .mediaURL)
        thumbnailURL = try container.decodeIfPresent(String.self, forKey: .thumbnailURL)
        duration = try container.decode(Double.self, forKey: .duration)
        filters = try container.decode([StoryFilter].self, forKey: .filters)
        stickers = try container.decode([StorySticker].self, forKey: .stickers)
        textElements = try container.decode([StoryTextElement].self, forKey: .textElements)
        drawings = try container.decode([StoryDrawing].self, forKey: .drawings)
        backgroundColor = try container.decodeIfPresent(CodableColor.self, forKey: .backgroundColor)
        music = try container.decodeIfPresent(StoryMusic.self, forKey: .music)
        poll = try container.decodeIfPresent(StoryPoll.self, forKey: .poll)
        question = try container.decodeIfPresent(StoryQuestion.self, forKey: .question)
        quiz = try container.decodeIfPresent(StoryQuiz.self, forKey: .quiz)
        countdown = try container.decodeIfPresent(StoryCountdown.self, forKey: .countdown)
        linkURL = try container.decodeIfPresent(String.self, forKey: .linkURL)
        location = try container.decodeIfPresent(LocationData.self, forKey: .location)
        privacy = try container.decode(StoryPrivacy.self, forKey: .privacy)
        allowReplies = try container.decode(Bool.self, forKey: .allowReplies)
        allowSharing = try container.decode(Bool.self, forKey: .allowSharing)
        allowScreenshots = try container.decode(Bool.self, forKey: .allowScreenshots)
        hiddenFrom = try container.decode([String].self, forKey: .hiddenFrom)
        customListIds = try container.decode([String].self, forKey: .customListIds)
        views = try container.decode([StoryViewer].self, forKey: .views)
        replies = try container.decode([StoryReply].self, forKey: .replies)
        reactions = try container.decode([String: Int].self, forKey: .reactions)
        insights = try container.decode(StoryInsights.self, forKey: .insights)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        expiresAt = try container.decode(Date.self, forKey: .expiresAt)
        isInHighlight = try container.decode(Bool.self, forKey: .isInHighlight)
        highlightId = try container.decodeIfPresent(String.self, forKey: .highlightId)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(authorId, forKey: .authorId)
        try container.encode(authorName, forKey: .authorName)
        try container.encode(authorUsername, forKey: .authorUsername)
        try container.encode(authorImageURL, forKey: .authorImageURL)
        try container.encode(authorIsVerified, forKey: .authorIsVerified)
        try container.encode(type, forKey: .type)
        try container.encodeIfPresent(mediaURL, forKey: .mediaURL)
        try container.encodeIfPresent(thumbnailURL, forKey: .thumbnailURL)
        try container.encode(duration, forKey: .duration)
        try container.encode(filters, forKey: .filters)
        try container.encode(stickers, forKey: .stickers)
        try container.encode(textElements, forKey: .textElements)
        try container.encode(drawings, forKey: .drawings)
        try container.encodeIfPresent(backgroundColor, forKey: .backgroundColor)
        try container.encodeIfPresent(music, forKey: .music)
        try container.encodeIfPresent(poll, forKey: .poll)
        try container.encodeIfPresent(question, forKey: .question)
        try container.encodeIfPresent(quiz, forKey: .quiz)
        try container.encodeIfPresent(countdown, forKey: .countdown)
        try container.encodeIfPresent(linkURL, forKey: .linkURL)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encode(privacy, forKey: .privacy)
        try container.encode(allowReplies, forKey: .allowReplies)
        try container.encode(allowSharing, forKey: .allowSharing)
        try container.encode(allowScreenshots, forKey: .allowScreenshots)
        try container.encode(hiddenFrom, forKey: .hiddenFrom)
        try container.encode(customListIds, forKey: .customListIds)
        try container.encode(views, forKey: .views)
        try container.encode(replies, forKey: .replies)
        try container.encode(reactions, forKey: .reactions)
        try container.encode(insights, forKey: .insights)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(expiresAt, forKey: .expiresAt)
        try container.encode(isInHighlight, forKey: .isInHighlight)
        try container.encodeIfPresent(highlightId, forKey: .highlightId)
    }
    
    // MARK: - Methods
    public func addView(userId: String, username: String) {
        let view = StoryViewer(userId: userId, username: username)
        views.append(view)
        insights.views += 1
        if !views.contains(where: { $0.userId == userId && $0.id != view.id }) {
            insights.uniqueViewers += 1
        }
    }
    
    public func addReply(userId: String, username: String, userImageURL: String, content: String, reaction: String? = nil) {
        let reply = StoryReply(userId: userId, username: username, userImageURL: userImageURL, content: content, reactionType: reaction)
        replies.append(reply)
        insights.replies += 1
    }
    
    public func addReaction(emoji: String) {
        reactions[emoji, default: 0] += 1
    }
}

// MARK: - Codable Color Helper
public struct CodableColor: Codable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double
    
    public init(_ color: Color) {
        // Convert to UIColor to get RGBA components
        let uiColor = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.red = Double(r)
        self.green = Double(g)
        self.blue = Double(b)
        self.alpha = Double(a)
    }
    
    public var color: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }
}

// MARK: - Mock Data
extension EnhancedStory {
    public static var mockStories: [EnhancedStory] {
        [
            // Photo Story with Text
            EnhancedStory(
                authorId: "user1",
                authorName: "Shot By Keonta",
                authorUsername: "sbkeonta_",
                authorImageURL: "user-profile-image",
                authorIsVerified: true,
                type: .photo,
                mediaURL: "friend_post",
                textElements: [
                    StoryTextElement(text: "Good Vibes Only! 🌟", position: CGPoint(x: 200, y: 600), font: .neon, textColor: CodableColor(.white))
                ],
                privacy: .everyone,
                views: Array(repeating: StoryViewer(userId: "viewer\(Int.random(in: 1...100))", username: "viewer"), count: 234)
            ),
            
            // Poll Story
            EnhancedStory(
                authorId: "user2",
                authorName: "scatzripky6",
                authorUsername: "scatzripky6",
                authorImageURL: "friend_profile",
                type: .poll,
                backgroundColor: CodableColor(.blue),
                poll: StoryPoll(
                    question: "Which song should I drop next?",
                    options: [
                        StoryPoll.PollOption(text: "Track A 🔥", votes: 45, percentage: 56),
                        StoryPoll.PollOption(text: "Track B 💎", votes: 35, percentage: 44)
                    ],
                    totalVotes: 80
                ),
                privacy: .friends
            ),
            
            // Music Story
            EnhancedStory(
                authorId: "user3",
                authorName: "official.wayp",
                authorUsername: "official_wayp",
                authorImageURL: "friend_profile5",
                type: .music,
                mediaURL: "friend_post2",
                music: StoryMusic(
                    songId: "song1",
                    title: "RAGS 2 RICHES",
                    artist: "Official Wayp",
                    albumArt: "friend_profile5"
                ),
                privacy: .everyone
            ),
            
            // Countdown Story
            EnhancedStory(
                authorId: "user4",
                authorName: "bopfrm2800",
                authorUsername: "bopfrm2800",
                authorImageURL: "friend_profile2",
                type: .countdown,
                textElements: [
                    StoryTextElement(text: "Can't Wait!", position: CGPoint(x: 200, y: 200), font: .strong, textColor: CodableColor(.white))
                ],
                backgroundColor: CodableColor(.purple),
                countdown: StoryCountdown(
                    title: "Album Drop! 🎵",
                    endDate: Date().addingTimeInterval(172800),
                    color: CodableColor(.yellow)
                ),
                privacy: .closeFriends
            ),
            
            // Question Story
            EnhancedStory(
                authorId: "user5",
                authorName: "kleanupman__",
                authorUsername: "kleanupman__",
                authorImageURL: "friend_profile3",
                type: .question,
                backgroundColor: CodableColor(.orange),
                question: StoryQuestion(question: "Ask me anything! 💬"),
                privacy: .everyone
            )
        ]
    }
}

