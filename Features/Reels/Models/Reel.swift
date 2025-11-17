import Foundation
import SwiftUI
import AVFoundation

// MARK: - Reel Model
public final class Reel: Identifiable, ObservableObject, Codable {
    // Basic Info
    public let id: String
    public let authorId: String
    public let authorName: String
    public let authorUsername: String
    public let authorImageURL: String
    public var authorIsVerified: Bool
    
    // Video Content
    public var videoURL: String
    public var thumbnailURL: String
    public var duration: Double // seconds
    public var aspectRatio: Double // width/height
    public var resolution: VideoResolution
    
    // Content
    public var caption: String
    public var hashtags: [String]
    public var mentions: [String] // Usernames
    
    // Audio
    public var audio: ReelAudio?
    public var originalAudio: Bool // User created audio or used existing
    
    // Effects & Editing
    public var filters: [VideoFilter]
    public var effects: [VideoEffect]
    public var speed: PlaybackSpeed
    public var transitions: [VideoTransition]
    public var textOverlays: [TextOverlay]
    public var stickers: [ReelSticker]
    
    // Engagement
    @Published public var likes: Int
    @Published public var comments: Int
    @Published public var shares: Int
    @Published public var saves: Int
    @Published public var remixes: Int // Duet/Stitch count
    @Published public var isLiked: Bool
    @Published public var isSaved: Bool
    
    // Views & Watch Time
    @Published public var views: Int
    @Published public var averageWatchTime: Double
    @Published public var completionRate: Double // percentage
    @Published public var loopCount: Int
    
    // Privacy & Settings
    public var privacy: ReelPrivacy
    public var allowComments: Bool
    public var allowDuets: Bool
    public var allowStitch: Bool
    public var allowDownload: Bool
    public var allowRemix: Bool
    
    // Discovery & Algorithm
    public var isForYouEligible: Bool
    public var isTrending: Bool
    public var trendingScore: Double // 0-100
    public var category: ReelCategory
    public var tags: [String]
    
    // Monetization
    public var isSponsoredContent: Bool
    public var brandedHashtags: [String]
    public var productTags: [ProductTag]
    
    // Metadata
    public let createdAt: Date
    public var location: LocationData?
    
    // Duet/Stitch Info
    public var isRemix: Bool
    public var originalReelId: String?
    public var remixType: RemixType?
    
    // CodingKeys
    enum CodingKeys: String, CodingKey {
        case id, authorId, authorName, authorUsername, authorImageURL, authorIsVerified
        case videoURL, thumbnailURL, duration, aspectRatio, resolution
        case caption, hashtags, mentions
        case audio, originalAudio
        case filters, effects, speed, transitions, textOverlays, stickers
        case likes, comments, shares, saves, remixes, isLiked, isSaved
        case views, averageWatchTime, completionRate, loopCount
        case privacy, allowComments, allowDuets, allowStitch, allowDownload, allowRemix
        case isForYouEligible, isTrending, trendingScore, category, tags
        case isSponsoredContent, brandedHashtags, productTags
        case createdAt, location
        case isRemix, originalReelId, remixType
    }
    
    // MARK: - Init
    public init(
        id: String = UUID().uuidString,
        authorId: String,
        authorName: String,
        authorUsername: String,
        authorImageURL: String,
        authorIsVerified: Bool = false,
        videoURL: String,
        thumbnailURL: String,
        duration: Double,
        aspectRatio: Double = 9.0/16.0,
        resolution: VideoResolution = .hd1080,
        caption: String = "",
        hashtags: [String] = [],
        mentions: [String] = [],
        audio: ReelAudio? = nil,
        originalAudio: Bool = true,
        filters: [VideoFilter] = [],
        effects: [VideoEffect] = [],
        speed: PlaybackSpeed = .normal,
        transitions: [VideoTransition] = [],
        textOverlays: [TextOverlay] = [],
        stickers: [ReelSticker] = [],
        likes: Int = 0,
        comments: Int = 0,
        shares: Int = 0,
        saves: Int = 0,
        remixes: Int = 0,
        isLiked: Bool = false,
        isSaved: Bool = false,
        views: Int = 0,
        averageWatchTime: Double = 0,
        completionRate: Double = 0,
        loopCount: Int = 0,
        privacy: ReelPrivacy = .publicReel,
        allowComments: Bool = true,
        allowDuets: Bool = true,
        allowStitch: Bool = true,
        allowDownload: Bool = false,
        allowRemix: Bool = true,
        isForYouEligible: Bool = true,
        isTrending: Bool = false,
        trendingScore: Double = 0,
        category: ReelCategory = .entertainment,
        tags: [String] = [],
        isSponsoredContent: Bool = false,
        brandedHashtags: [String] = [],
        productTags: [ProductTag] = [],
        createdAt: Date = Date(),
        location: LocationData? = nil,
        isRemix: Bool = false,
        originalReelId: String? = nil,
        remixType: RemixType? = nil
    ) {
        self.id = id
        self.authorId = authorId
        self.authorName = authorName
        self.authorUsername = authorUsername
        self.authorImageURL = authorImageURL
        self.authorIsVerified = authorIsVerified
        self.videoURL = videoURL
        self.thumbnailURL = thumbnailURL
        self.duration = duration
        self.aspectRatio = aspectRatio
        self.resolution = resolution
        self.caption = caption
        self.hashtags = hashtags
        self.mentions = mentions
        self.audio = audio
        self.originalAudio = originalAudio
        self.filters = filters
        self.effects = effects
        self.speed = speed
        self.transitions = transitions
        self.textOverlays = textOverlays
        self.stickers = stickers
        self.likes = likes
        self.comments = comments
        self.shares = shares
        self.saves = saves
        self.remixes = remixes
        self.isLiked = isLiked
        self.isSaved = isSaved
        self.views = views
        self.averageWatchTime = averageWatchTime
        self.completionRate = completionRate
        self.loopCount = loopCount
        self.privacy = privacy
        self.allowComments = allowComments
        self.allowDuets = allowDuets
        self.allowStitch = allowStitch
        self.allowDownload = allowDownload
        self.allowRemix = allowRemix
        self.isForYouEligible = isForYouEligible
        self.isTrending = isTrending
        self.trendingScore = trendingScore
        self.category = category
        self.tags = tags
        self.isSponsoredContent = isSponsoredContent
        self.brandedHashtags = brandedHashtags
        self.productTags = productTags
        self.createdAt = createdAt
        self.location = location
        self.isRemix = isRemix
        self.originalReelId = originalReelId
        self.remixType = remixType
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
        videoURL = try container.decode(String.self, forKey: .videoURL)
        thumbnailURL = try container.decode(String.self, forKey: .thumbnailURL)
        duration = try container.decode(Double.self, forKey: .duration)
        aspectRatio = try container.decode(Double.self, forKey: .aspectRatio)
        resolution = try container.decode(VideoResolution.self, forKey: .resolution)
        caption = try container.decode(String.self, forKey: .caption)
        hashtags = try container.decode([String].self, forKey: .hashtags)
        mentions = try container.decode([String].self, forKey: .mentions)
        audio = try container.decodeIfPresent(ReelAudio.self, forKey: .audio)
        originalAudio = try container.decode(Bool.self, forKey: .originalAudio)
        filters = try container.decode([VideoFilter].self, forKey: .filters)
        effects = try container.decode([VideoEffect].self, forKey: .effects)
        speed = try container.decode(PlaybackSpeed.self, forKey: .speed)
        transitions = try container.decode([VideoTransition].self, forKey: .transitions)
        textOverlays = try container.decode([TextOverlay].self, forKey: .textOverlays)
        stickers = try container.decode([ReelSticker].self, forKey: .stickers)
        likes = try container.decode(Int.self, forKey: .likes)
        comments = try container.decode(Int.self, forKey: .comments)
        shares = try container.decode(Int.self, forKey: .shares)
        saves = try container.decode(Int.self, forKey: .saves)
        remixes = try container.decode(Int.self, forKey: .remixes)
        isLiked = try container.decode(Bool.self, forKey: .isLiked)
        isSaved = try container.decode(Bool.self, forKey: .isSaved)
        views = try container.decode(Int.self, forKey: .views)
        averageWatchTime = try container.decode(Double.self, forKey: .averageWatchTime)
        completionRate = try container.decode(Double.self, forKey: .completionRate)
        loopCount = try container.decode(Int.self, forKey: .loopCount)
        privacy = try container.decode(ReelPrivacy.self, forKey: .privacy)
        allowComments = try container.decode(Bool.self, forKey: .allowComments)
        allowDuets = try container.decode(Bool.self, forKey: .allowDuets)
        allowStitch = try container.decode(Bool.self, forKey: .allowStitch)
        allowDownload = try container.decode(Bool.self, forKey: .allowDownload)
        allowRemix = try container.decode(Bool.self, forKey: .allowRemix)
        isForYouEligible = try container.decode(Bool.self, forKey: .isForYouEligible)
        isTrending = try container.decode(Bool.self, forKey: .isTrending)
        trendingScore = try container.decode(Double.self, forKey: .trendingScore)
        category = try container.decode(ReelCategory.self, forKey: .category)
        tags = try container.decode([String].self, forKey: .tags)
        isSponsoredContent = try container.decode(Bool.self, forKey: .isSponsoredContent)
        brandedHashtags = try container.decode([String].self, forKey: .brandedHashtags)
        productTags = try container.decode([ProductTag].self, forKey: .productTags)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        location = try container.decodeIfPresent(LocationData.self, forKey: .location)
        isRemix = try container.decode(Bool.self, forKey: .isRemix)
        originalReelId = try container.decodeIfPresent(String.self, forKey: .originalReelId)
        remixType = try container.decodeIfPresent(RemixType.self, forKey: .remixType)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(authorId, forKey: .authorId)
        try container.encode(authorName, forKey: .authorName)
        try container.encode(authorUsername, forKey: .authorUsername)
        try container.encode(authorImageURL, forKey: .authorImageURL)
        try container.encode(authorIsVerified, forKey: .authorIsVerified)
        try container.encode(videoURL, forKey: .videoURL)
        try container.encode(thumbnailURL, forKey: .thumbnailURL)
        try container.encode(duration, forKey: .duration)
        try container.encode(aspectRatio, forKey: .aspectRatio)
        try container.encode(resolution, forKey: .resolution)
        try container.encode(caption, forKey: .caption)
        try container.encode(hashtags, forKey: .hashtags)
        try container.encode(mentions, forKey: .mentions)
        try container.encodeIfPresent(audio, forKey: .audio)
        try container.encode(originalAudio, forKey: .originalAudio)
        try container.encode(filters, forKey: .filters)
        try container.encode(effects, forKey: .effects)
        try container.encode(speed, forKey: .speed)
        try container.encode(transitions, forKey: .transitions)
        try container.encode(textOverlays, forKey: .textOverlays)
        try container.encode(stickers, forKey: .stickers)
        try container.encode(likes, forKey: .likes)
        try container.encode(comments, forKey: .comments)
        try container.encode(shares, forKey: .shares)
        try container.encode(saves, forKey: .saves)
        try container.encode(remixes, forKey: .remixes)
        try container.encode(isLiked, forKey: .isLiked)
        try container.encode(isSaved, forKey: .isSaved)
        try container.encode(views, forKey: .views)
        try container.encode(averageWatchTime, forKey: .averageWatchTime)
        try container.encode(completionRate, forKey: .completionRate)
        try container.encode(loopCount, forKey: .loopCount)
        try container.encode(privacy, forKey: .privacy)
        try container.encode(allowComments, forKey: .allowComments)
        try container.encode(allowDuets, forKey: .allowDuets)
        try container.encode(allowStitch, forKey: .allowStitch)
        try container.encode(allowDownload, forKey: .allowDownload)
        try container.encode(allowRemix, forKey: .allowRemix)
        try container.encode(isForYouEligible, forKey: .isForYouEligible)
        try container.encode(isTrending, forKey: .isTrending)
        try container.encode(trendingScore, forKey: .trendingScore)
        try container.encode(category, forKey: .category)
        try container.encode(tags, forKey: .tags)
        try container.encode(isSponsoredContent, forKey: .isSponsoredContent)
        try container.encode(brandedHashtags, forKey: .brandedHashtags)
        try container.encode(productTags, forKey: .productTags)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encode(isRemix, forKey: .isRemix)
        try container.encodeIfPresent(originalReelId, forKey: .originalReelId)
        try container.encodeIfPresent(remixType, forKey: .remixType)
    }
    
    // MARK: - Methods
    public func toggleLike() {
        isLiked.toggle()
        likes += isLiked ? 1 : -1
    }
    
    public func toggleSave() {
        isSaved.toggle()
        saves += isSaved ? 1 : -1
    }
    
    public func incrementViews() {
        views += 1
    }
    
    public func recordWatchTime(_ seconds: Double) {
        let totalWatchTime = averageWatchTime * Double(views - 1) + seconds
        averageWatchTime = totalWatchTime / Double(views)
        completionRate = (seconds / duration) * 100.0
    }
}

// MARK: - Supporting Types

public enum VideoResolution: String, Codable {
    case sd480 = "480p"
    case hd720 = "720p"
    case hd1080 = "1080p"
    case uhd4k = "4K"
}

public enum PlaybackSpeed: String, Codable {
    case veryFast = "3x"
    case fast = "2x"
    case slightlyFast = "1.5x"
    case normal = "1x"
    case slow = "0.5x"
    case verySlow = "0.3x"
    
    var multiplier: Float {
        switch self {
        case .veryFast: return 3.0
        case .fast: return 2.0
        case .slightlyFast: return 1.5
        case .normal: return 1.0
        case .slow: return 0.5
        case .verySlow: return 0.3
        }
    }
}

public enum ReelPrivacy: String, Codable {
    case publicReel = "Public"
    case friends = "Friends"
    case privateReel = "Private"
}

public enum ReelCategory: String, Codable, CaseIterable {
    case entertainment = "Entertainment"
    case comedy = "Comedy"
    case dance = "Dance"
    case music = "Music"
    case sports = "Sports"
    case gaming = "Gaming"
    case food = "Food"
    case fashion = "Fashion"
    case beauty = "Beauty"
    case fitness = "Fitness"
    case travel = "Travel"
    case education = "Education"
    case diy = "DIY & Crafts"
    case pets = "Pets & Animals"
    case technology = "Technology"
    case art = "Art & Design"
    case lifestyle = "Lifestyle"
    case vlog = "Vlog"
}

public enum RemixType: String, Codable {
    case duet = "Duet"
    case stitch = "Stitch"
    case greenScreen = "Green Screen"
    case reaction = "Reaction"
}

public struct ReelAudio: Codable {
    public let id: String
    public let title: String
    public let artist: String
    public let albumArt: String?
    public let duration: Double
    public var usageCount: Int // How many reels use this audio
    public let isTrending: Bool
    public let isOriginal: Bool
    
    public init(id: String, title: String, artist: String, albumArt: String? = nil, duration: Double, usageCount: Int = 0, isTrending: Bool = false, isOriginal: Bool = false) {
        self.id = id
        self.title = title
        self.artist = artist
        self.albumArt = albumArt
        self.duration = duration
        self.usageCount = usageCount
        self.isTrending = isTrending
        self.isOriginal = isOriginal
    }
}

public struct VideoFilter: Identifiable, Codable {
    public let id: String
    public let name: String
    public let type: FilterType
    public var intensity: Double // 0-1
    
    public enum FilterType: String, Codable {
        case vintage, noir, vivid, warm, cool, dramatic, soft, sharp
    }
    
    public init(id: String = UUID().uuidString, name: String, type: FilterType, intensity: Double = 1.0) {
        self.id = id
        self.name = name
        self.type = type
        self.intensity = intensity
    }
}

public struct VideoEffect: Identifiable, Codable {
    public let id: String
    public let name: String
    public let type: EffectType
    public var startTime: Double
    public var duration: Double
    
    public enum EffectType: String, Codable {
        case zoom, pan, rotate, fade, glitch, blur, colorShift, shake
    }
    
    public init(id: String = UUID().uuidString, name: String, type: EffectType, startTime: Double = 0, duration: Double = 0) {
        self.id = id
        self.name = name
        self.type = type
        self.startTime = startTime
        self.duration = duration
    }
}

public struct VideoTransition: Identifiable, Codable {
    public let id: String
    public let type: TransitionType
    public let timestamp: Double
    
    public enum TransitionType: String, Codable {
        case cut, fade, dissolve, wipe, zoom, spin
    }
    
    public init(id: String = UUID().uuidString, type: TransitionType, timestamp: Double) {
        self.id = id
        self.type = type
        self.timestamp = timestamp
    }
}

public struct TextOverlay: Identifiable, Codable {
    public let id: String
    public var text: String
    public var startTime: Double
    public var duration: Double
    public var position: CGPoint
    public var fontSize: Double
    public var color: CodableColor
    public var animation: TextAnimation?
    
    public enum TextAnimation: String, Codable {
        case fade, slide, bounce, typewriter, zoom, flash
    }
    
    public init(id: String = UUID().uuidString, text: String, startTime: Double = 0, duration: Double = 3.0, position: CGPoint = .zero, fontSize: Double = 24, color: CodableColor = CodableColor(.white), animation: TextAnimation? = nil) {
        self.id = id
        self.text = text
        self.startTime = startTime
        self.duration = duration
        self.position = position
        self.fontSize = fontSize
        self.color = color
        self.animation = animation
    }
}

public struct ReelSticker: Identifiable, Codable {
    public let id: String
    public let type: StickerType
    public var startTime: Double
    public var duration: Double
    public var position: CGPoint
    public var scale: Double
    public var rotation: Double
    
    public enum StickerType: String, Codable {
        case emoji, gif, location, mention, hashtag, time, custom
    }
    
    public init(id: String = UUID().uuidString, type: StickerType, startTime: Double = 0, duration: Double = 0, position: CGPoint = .zero, scale: Double = 1.0, rotation: Double = 0) {
        self.id = id
        self.type = type
        self.startTime = startTime
        self.duration = duration
        self.position = position
        self.scale = scale
        self.rotation = rotation
    }
}

public struct ProductTag: Identifiable, Codable {
    public let id: String
    public let productName: String
    public let productURL: String
    public let price: String?
    public var position: CGPoint
    
    public init(id: String = UUID().uuidString, productName: String, productURL: String, price: String? = nil, position: CGPoint = .zero) {
        self.id = id
        self.productName = productName
        self.productURL = productURL
        self.price = price
        self.position = position
    }
}

// MARK: - Mock Data
extension Reel {
    public static var mockReels: [Reel] {
        [
            Reel(
                authorId: "user1",
                authorName: "Shot By Keonta",
                authorUsername: "sbkeonta_",
                authorImageURL: "user-profile-image",
                authorIsVerified: true,
                videoURL: "sample_reel_1",
                thumbnailURL: "friend_post",
                duration: 15.0,
                caption: "Behind the scenes of today's shoot! 🎬✨ #BTS #Photography",
                hashtags: ["BTS", "Photography", "VideoCreator"],
                audio: ReelAudio(id: "audio1", title: "Trending Beat", artist: "DJ Producer", duration: 15.0, usageCount: 15234, isTrending: true),
                likes: 12543,
                comments: 432,
                shares: 234,
                views: 45678,
                isTrending: true,
                trendingScore: 89.5,
                category: .entertainment
            ),
            
            Reel(
                authorId: "user2",
                authorName: "scatzripky6",
                authorUsername: "scatzripky6",
                authorImageURL: "friend_profile",
                videoURL: "sample_reel_2",
                thumbnailURL: "friend_post2",
                duration: 30.0,
                caption: "New track preview 🎵🔥 dropping soon!",
                hashtags: ["NewMusic", "ComingSoon"],
                audio: ReelAudio(id: "audio2", title: "Original Track", artist: "scatzripky6", duration: 30.0, isOriginal: true),
                likes: 8923,
                comments: 156,
                shares: 89,
                views: 23456,
                category: .music
            ),
            
            Reel(
                authorId: "user3",
                authorName: "official.wayp",
                authorUsername: "official_wayp",
                authorImageURL: "friend_profile5",
                videoURL: "sample_reel_3",
                thumbnailURL: "friend_post3",
                duration: 45.0,
                caption: "Studio session vibes 🎤",
                hashtags: ["StudioLife", "MusicProduction"],
                likes: 5432,
                comments: 89,
                views: 15678,
                category: .music
            )
        ]
    }
}

