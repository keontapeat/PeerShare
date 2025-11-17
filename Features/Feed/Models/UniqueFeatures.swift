import Foundation
import SwiftUI
import Combine

// MARK: - 🔥 UNIQUE PEERSHARE FEATURES - GAME CHANGERS! 🔥

// MARK: - 1. VIBE CHECK (Real-time mood-based feed)
/// Users set their current vibe/mood and see content matching that energy
public enum VibeType: String, Codable, CaseIterable {
    case hype = "🔥 Hype"
    case chill = "😎 Chill"
    case motivated = "💪 Motivated"
    case creative = "🎨 Creative"
    case laughs = "😂 Laughs"
    case deep = "🧠 Deep Thoughts"
    case party = "🎉 Party Mode"
    case feels = "💙 In My Feels"
    case grind = "⚡️ Grind Time"
    case blessed = "🙏 Blessed"
    
    var gradient: [Color] {
        switch self {
        case .hype: return [.red, .orange]
        case .chill: return [.blue, .cyan]
        case .motivated: return [.purple, .pink]
        case .creative: return [.pink, .yellow]
        case .laughs: return [.yellow, .green]
        case .deep: return [.indigo, .purple]
        case .party: return [.pink, .purple, .blue]
        case .feels: return [.blue, .purple]
        case .grind: return [.orange, .red]
        case .blessed: return [.green, .teal]
        }
    }
    
    var description: String {
        switch self {
        case .hype: return "Energy through the roof!"
        case .chill: return "Relaxed and vibing"
        case .motivated: return "Let's get it!"
        case .creative: return "Feeling artistic"
        case .laughs: return "Comedy hour"
        case .deep: return "Philosophical mode"
        case .party: return "Turn up time"
        case .feels: return "Emotional and real"
        case .grind: return "Hustle mode activated"
        case .blessed: return "Grateful energy"
        }
    }
}

public struct VibeCheck: Codable {
    public let userId: String
    public var currentVibe: VibeType
    public let startTime: Date
    public var expiresAt: Date
    public var vibeStreak: Int // Days in a row setting vibe
    
    public init(userId: String, currentVibe: VibeType, startTime: Date = Date(), expiresAt: Date = Date().addingTimeInterval(14400), vibeStreak: Int = 1) {
        self.userId = userId
        self.currentVibe = currentVibe
        self.startTime = startTime
        self.expiresAt = expiresAt
        self.vibeStreak = vibeStreak
    }
}

// MARK: - 2. BOUNCE REACTIONS (Animated physics-based reactions)
/// Instead of boring static reactions, posts "bounce" with physics animations
public struct BounceReaction: Identifiable, Codable, Equatable {
    public let id: String
    public let type: BounceType
    public let userId: String
    public var velocity: Double
    public var amplitude: Double
    public let timestamp: Date
    
    public enum BounceType: String, Codable, Equatable {
        case fire = "🔥"
        case rocket = "🚀"
        case crown = "👑"
        case gem = "💎"
        case lightning = "⚡️"
        case stars = "✨"
        case wave = "🌊"
        case explosion = "💥"
    }
    
    public init(id: String = UUID().uuidString, type: BounceType, userId: String, velocity: Double = 1.5, amplitude: Double = 20.0, timestamp: Date = Date()) {
        self.id = id
        self.type = type
        self.userId = userId
        self.velocity = velocity
        self.amplitude = amplitude
        self.timestamp = timestamp
    }
}

// MARK: - 3. SQUAD GOALS (Collaborative content creation)
/// Multiple users can contribute to the same post in real-time
public struct SquadPost: Identifiable, Codable {
    public let id: String
    public let creatorId: String
    public var squadMembers: [SquadMember]
    public var contributions: [SquadContribution]
    public var isLive: Bool
    public let createdAt: Date
    public var maxMembers: Int
    
    public init(id: String = UUID().uuidString, creatorId: String, squadMembers: [SquadMember] = [], contributions: [SquadContribution] = [], isLive: Bool = true, createdAt: Date = Date(), maxMembers: Int = 10) {
        self.id = id
        self.creatorId = creatorId
        self.squadMembers = squadMembers
        self.contributions = contributions
        self.isLive = isLive
        self.createdAt = createdAt
        self.maxMembers = maxMembers
    }
}

public struct SquadMember: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let username: String
    public let role: SquadRole
    public let joinedAt: Date
    
    public enum SquadRole: String, Codable {
        case creator
        case coHost
        case contributor
    }
    
    public init(id: String = UUID().uuidString, userId: String, username: String, role: SquadRole, joinedAt: Date = Date()) {
        self.id = id
        self.userId = userId
        self.username = username
        self.role = role
        self.joinedAt = joinedAt
    }
}

public struct SquadContribution: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let type: ContributionType
    public let content: String
    public let timestamp: Date
    
    public enum ContributionType: String, Codable {
        case photo
        case video
        case text
        case audio
        case drawing
    }
    
    public init(id: String = UUID().uuidString, userId: String, type: ContributionType, content: String, timestamp: Date = Date()) {
        self.id = id
        self.userId = userId
        self.type = type
        self.content = content
        self.timestamp = timestamp
    }
}

// MARK: - 4. HYPE METER (Viral potential indicator)
/// AI-powered viral prediction that shows how likely content is to blow up
public struct HypeMeter: Codable {
    public var score: Double // 0-100
    public var trend: TrendDirection
    public var factors: [HypeFactor]
    public var predictedReach: Int
    public var peakTime: Date?
    
    public enum TrendDirection: String, Codable {
        case rising = "📈"
        case peaked = "🔝"
        case steady = "➡️"
        case declining = "📉"
    }
    
    public struct HypeFactor: Codable {
        public let name: String
        public let impact: Double // -1 to 1
        public let description: String
        
        public init(name: String, impact: Double, description: String) {
            self.name = name
            self.impact = impact
            self.description = description
        }
    }
    
    public init(score: Double = 0, trend: TrendDirection = .steady, factors: [HypeFactor] = [], predictedReach: Int = 0, peakTime: Date? = nil) {
        self.score = score
        self.trend = trend
        self.factors = factors
        self.predictedReach = predictedReach
        self.peakTime = peakTime
    }
}

// MARK: - 5. FLEX POINTS (Gamification system)
/// Earn points for engagement, creativity, and influence
public struct FlexPoints: Codable {
    public var totalPoints: Int
    public var level: Int
    public var currentLevelPoints: Int
    public var nextLevelPoints: Int
    public var badges: [FlexBadge]
    public var rank: String
    public var percentile: Double
    
    public init(totalPoints: Int = 0, level: Int = 1, currentLevelPoints: Int = 0, nextLevelPoints: Int = 100, badges: [FlexBadge] = [], rank: String = "Rookie", percentile: Double = 0) {
        self.totalPoints = totalPoints
        self.level = level
        self.currentLevelPoints = currentLevelPoints
        self.nextLevelPoints = nextLevelPoints
        self.badges = badges
        self.rank = rank
        self.percentile = percentile
    }
}

public struct FlexBadge: Identifiable, Codable {
    public let id: String
    public let name: String
    public let emoji: String
    public let description: String
    public let rarity: BadgeRarity
    public let earnedAt: Date
    
    public enum BadgeRarity: String, Codable {
        case common
        case rare
        case epic
        case legendary
    }
    
    public init(id: String = UUID().uuidString, name: String, emoji: String, description: String, rarity: BadgeRarity, earnedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.description = description
        self.rarity = rarity
        self.earnedAt = earnedAt
    }
}

// MARK: - 6. GHOST MODE (Anonymous viewing & interactions)
/// Browse and interact anonymously with special features
public struct GhostMode: Codable {
    public var isActive: Bool
    public var expiresAt: Date?
    public var viewedPosts: [String] // Post IDs
    public var ghostReactions: [String: String] // PostID: Reaction
    public var allowedBy: GhostPermission
    
    public enum GhostPermission: String, Codable {
        case everyone
        case friendsOnly
        case closeFriends
        case custom
    }
    
    public init(isActive: Bool = false, expiresAt: Date? = nil, viewedPosts: [String] = [], ghostReactions: [String: String] = [:], allowedBy: GhostPermission = .friendsOnly) {
        self.isActive = isActive
        self.expiresAt = expiresAt
        self.viewedPosts = viewedPosts
        self.ghostReactions = ghostReactions
        self.allowedBy = allowedBy
    }
}

// MARK: - 7. TIME CAPSULE POSTS (Future-scheduled reveals)
/// Create posts that unlock at specific times or when conditions are met
public struct TimeCapsulePost: Identifiable, Codable {
    public let id: String
    public let postId: String
    public var unlockCondition: UnlockCondition
    public var isUnlocked: Bool
    public let createdAt: Date
    public var unlockMessage: String?
    public var notifyFollowers: Bool
    
    public enum UnlockCondition: Codable {
        case date(Date)
        case followerCount(Int)
        case likes(Int)
        case location(String, Double, Double) // Name, Lat, Long
        case achievement(String)
        
        enum CodingKeys: String, CodingKey {
            case type, date, followerCount, likes, locationName, latitude, longitude, achievement
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case .date(let date):
                try container.encode("date", forKey: .type)
                try container.encode(date, forKey: .date)
            case .followerCount(let count):
                try container.encode("followerCount", forKey: .type)
                try container.encode(count, forKey: .followerCount)
            case .likes(let count):
                try container.encode("likes", forKey: .type)
                try container.encode(count, forKey: .likes)
            case .location(let name, let lat, let long):
                try container.encode("location", forKey: .type)
                try container.encode(name, forKey: .locationName)
                try container.encode(lat, forKey: .latitude)
                try container.encode(long, forKey: .longitude)
            case .achievement(let name):
                try container.encode("achievement", forKey: .type)
                try container.encode(name, forKey: .achievement)
            }
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let type = try container.decode(String.self, forKey: .type)
            
            switch type {
            case "date":
                let date = try container.decode(Date.self, forKey: .date)
                self = .date(date)
            case "followerCount":
                let count = try container.decode(Int.self, forKey: .followerCount)
                self = .followerCount(count)
            case "likes":
                let count = try container.decode(Int.self, forKey: .likes)
                self = .likes(count)
            case "location":
                let name = try container.decode(String.self, forKey: .locationName)
                let lat = try container.decode(Double.self, forKey: .latitude)
                let long = try container.decode(Double.self, forKey: .longitude)
                self = .location(name, lat, long)
            case "achievement":
                let name = try container.decode(String.self, forKey: .achievement)
                self = .achievement(name)
            default:
                throw DecodingError.dataCorruptedError(forKey: .type, in: container, debugDescription: "Invalid type")
            }
        }
    }
    
    public init(id: String = UUID().uuidString, postId: String, unlockCondition: UnlockCondition, isUnlocked: Bool = false, createdAt: Date = Date(), unlockMessage: String? = nil, notifyFollowers: Bool = true) {
        self.id = id
        self.postId = postId
        self.unlockCondition = unlockCondition
        self.isUnlocked = isUnlocked
        self.createdAt = createdAt
        self.unlockMessage = unlockMessage
        self.notifyFollowers = notifyFollowers
    }
}

// MARK: - 8. ENERGY TRANSFER (Send engagement energy to boost posts)
/// Users can "gift" their engagement power to boost friends' content
public struct EnergyTransfer: Identifiable, Codable {
    public let id: String
    public let fromUserId: String
    public let toPostId: String
    public var energyAmount: Int
    public let transferType: EnergyType
    public let timestamp: Date
    public var boostDuration: TimeInterval
    
    public enum EnergyType: String, Codable {
        case visibility = "👁️ Visibility Boost"
        case engagement = "💬 Engagement Boost"
        case reach = "🌍 Reach Boost"
        case trending = "🔥 Trending Boost"
    }
    
    public init(id: String = UUID().uuidString, fromUserId: String, toPostId: String, energyAmount: Int, transferType: EnergyType, timestamp: Date = Date(), boostDuration: TimeInterval = 3600) {
        self.id = id
        self.fromUserId = fromUserId
        self.toPostId = toPostId
        self.energyAmount = energyAmount
        self.transferType = transferType
        self.timestamp = timestamp
        self.boostDuration = boostDuration
    }
}

// MARK: - 9. CIRCLES (Dynamic friend groups with shared feeds)
/// Auto-organizing friend groups based on interactions and interests
public struct UserCircle: Identifiable, Codable {
    public let id: String
    public let name: String
    public var emoji: String
    public var members: [String] // User IDs
    public var isAutoGenerated: Bool
    public var privacy: CirclePrivacy
    public var sharedFeed: Bool
    public let createdAt: Date
    public var colorTheme: [Color] {
        switch circleType {
        case .closeSquad: return [.purple, .pink]
        case .workCrew: return [.blue, .cyan]
        case .familyVibes: return [.green, .teal]
        case .partyPeople: return [.orange, .red]
        case .creativeCrew: return [.pink, .yellow]
        case .gymBros: return [.red, .orange]
        case .gamingSquad: return [.purple, .blue]
        case .musicMafia: return [.pink, .purple]
        case .custom: return [.gray, .blue]
        }
    }
    public var circleType: CircleType
    
    public enum CirclePrivacy: String, Codable {
        case privateCircle
        case friendsVisible
        case publicCircle
    }
    
    public enum CircleType: String, Codable {
        case closeSquad
        case workCrew
        case familyVibes
        case partyPeople
        case creativeCrew
        case gymBros
        case gamingSquad
        case musicMafia
        case custom
    }
    
    public init(id: String = UUID().uuidString, name: String, emoji: String, members: [String] = [], isAutoGenerated: Bool = false, privacy: CirclePrivacy = .privateCircle, sharedFeed: Bool = true, createdAt: Date = Date(), circleType: CircleType = .custom) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.members = members
        self.isAutoGenerated = isAutoGenerated
        self.privacy = privacy
        self.sharedFeed = sharedFeed
        self.createdAt = createdAt
        self.circleType = circleType
    }
}

// MARK: - 10. REMIX CULTURE (Transform others' content creatively)
/// Go beyond duets - remix posts with filters, edits, mashups
public struct RemixPost: Identifiable, Codable {
    public let id: String
    public let originalPostId: String
    public let remixerId: String
    public var remixType: RemixType
    public var modifications: [RemixModification]
    public var creditsOriginal: Bool
    public let createdAt: Date
    
    public enum RemixType: String, Codable {
        case filter = "🎨 Filter"
        case mashup = "🔀 Mashup"
        case speedEdit = "⚡️ Speed Edit"
        case reverb = "🌀 Reverb"
        case commentary = "🗣️ Commentary"
        case parody = "😂 Parody"
        case tribute = "👑 Tribute"
    }
    
    public struct RemixModification: Codable {
        public let type: String
        public let value: String
        
        public init(type: String, value: String) {
            self.type = type
            self.value = value
        }
    }
    
    public init(id: String = UUID().uuidString, originalPostId: String, remixerId: String, remixType: RemixType, modifications: [RemixModification] = [], creditsOriginal: Bool = true, createdAt: Date = Date()) {
        self.id = id
        self.originalPostId = originalPostId
        self.remixerId = remixerId
        self.remixType = remixType
        self.modifications = modifications
        self.creditsOriginal = creditsOriginal
        self.createdAt = createdAt
    }
}

// MARK: - 11. PEER CHALLENGES (Interactive challenges between users)
/// Challenge friends to content creation battles with real-time voting
public struct PeerChallenge: Identifiable, Codable {
    public let id: String
    public let challengerId: String
    public var challengedUsers: [String]
    public let title: String
    public let description: String
    public var entries: [ChallengeEntry]
    public var votes: [String: String] // UserID: EntryID
    public let startDate: Date
    public let endDate: Date
    public var prize: ChallengePrize?
    public var status: ChallengeStatus
    
    public enum ChallengeStatus: String, Codable {
        case pending
        case active
        case voting
        case completed
    }
    
    public init(id: String = UUID().uuidString, challengerId: String, challengedUsers: [String], title: String, description: String, entries: [ChallengeEntry] = [], votes: [String: String] = [:], startDate: Date = Date(), endDate: Date = Date().addingTimeInterval(86400), prize: ChallengePrize? = nil, status: ChallengeStatus = .pending) {
        self.id = id
        self.challengerId = challengerId
        self.challengedUsers = challengedUsers
        self.title = title
        self.description = description
        self.entries = entries
        self.votes = votes
        self.startDate = startDate
        self.endDate = endDate
        self.prize = prize
        self.status = status
    }
}

public struct ChallengeEntry: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let postId: String
    public let submittedAt: Date
    public var voteCount: Int
    
    public init(id: String = UUID().uuidString, userId: String, postId: String, submittedAt: Date = Date(), voteCount: Int = 0) {
        self.id = id
        self.userId = userId
        self.postId = postId
        self.submittedAt = submittedAt
        self.voteCount = voteCount
    }
}

public struct ChallengePrize: Codable {
    public let type: PrizeType
    public let value: String
    public let description: String
    
    public enum PrizeType: String, Codable {
        case flexPoints
        case badge
        case feature
        case custom
    }
    
    public init(type: PrizeType, value: String, description: String) {
        self.type = type
        self.value = value
        self.description = description
    }
}

// MARK: - 12. AURA SCORE (Social influence metric)
/// Unique scoring system based on authenticity, creativity, and community impact
public struct AuraScore: Codable {
    public var totalScore: Double // 0-1000
    public var authenticity: Double // 0-100
    public var creativity: Double // 0-100
    public var influence: Double // 0-100
    public var consistency: Double // 0-100
    public var community: Double // 0-100
    public var trend: AuraTrend
    public var lastUpdated: Date
    
    public enum AuraTrend: String, Codable {
        case surging = "🚀"
        case growing = "📈"
        case stable = "💫"
        case fluctuating = "📊"
    }
    
    public var auraLevel: String {
        switch totalScore {
        case 0..<100: return "Starter"
        case 100..<250: return "Rising"
        case 250..<500: return "Solid"
        case 500..<750: return "Elite"
        case 750..<900: return "Legendary"
        case 900...1000: return "Mythic"
        default: return "Unknown"
        }
    }
    
    public init(totalScore: Double = 0, authenticity: Double = 0, creativity: Double = 0, influence: Double = 0, consistency: Double = 0, community: Double = 0, trend: AuraTrend = .stable, lastUpdated: Date = Date()) {
        self.totalScore = totalScore
        self.authenticity = authenticity
        self.creativity = creativity
        self.influence = influence
        self.consistency = consistency
        self.community = community
        self.trend = trend
        self.lastUpdated = lastUpdated
    }
}

// MARK: - 13. BLUEPRINT MODE (Behind-the-scenes content breakdown)
/// Show how content was created - settings, filters, techniques used
public struct ContentBlueprint: Codable {
    public let postId: String
    public var settings: [BlueprintSetting]
    public var tools: [String]
    public var techniques: [String]
    public var timeline: [BlueprintStep]
    public var isPublic: Bool
    
    public struct BlueprintSetting: Codable {
        public let name: String
        public let value: String
        public let category: String
        
        public init(name: String, value: String, category: String) {
            self.name = name
            self.value = value
            self.category = category
        }
    }
    
    public struct BlueprintStep: Identifiable, Codable {
        public let id: String
        public let step: Int
        public let description: String
        public let timestamp: Double
        
        public init(id: String = UUID().uuidString, step: Int, description: String, timestamp: Double) {
            self.id = id
            self.step = step
            self.description = description
            self.timestamp = timestamp
        }
    }
    
    public init(postId: String, settings: [BlueprintSetting] = [], tools: [String] = [], techniques: [String] = [], timeline: [BlueprintStep] = [], isPublic: Bool = true) {
        self.postId = postId
        self.settings = settings
        self.tools = tools
        self.techniques = techniques
        self.timeline = timeline
        self.isPublic = isPublic
    }
}

// MARK: - Mock Data for Unique Features
extension VibeCheck {
    public static var mockVibes: [VibeCheck] {
        [
            VibeCheck(userId: "user1", currentVibe: .hype, vibeStreak: 7),
            VibeCheck(userId: "user2", currentVibe: .grind, vibeStreak: 14),
            VibeCheck(userId: "user3", currentVibe: .chill, vibeStreak: 3)
        ]
    }
}

extension FlexPoints {
    public static var mockFlexPoints: FlexPoints {
        FlexPoints(
            totalPoints: 2450,
            level: 12,
            currentLevelPoints: 450,
            nextLevelPoints: 1000,
            badges: [
                FlexBadge(name: "Fire Starter", emoji: "🔥", description: "Got 100 fire reactions", rarity: .rare),
                FlexBadge(name: "Video Master", emoji: "🎬", description: "Created 50 videos", rarity: .epic),
                FlexBadge(name: "Influencer", emoji: "⭐️", description: "Reached 10K followers", rarity: .legendary)
            ],
            rank: "Elite Creator",
            percentile: 95.5
        )
    }
}

extension AuraScore {
    public static var mockAura: AuraScore {
        AuraScore(
            totalScore: 847,
            authenticity: 92,
            creativity: 88,
            influence: 85,
            consistency: 90,
            community: 87,
            trend: .surging
        )
    }
}

