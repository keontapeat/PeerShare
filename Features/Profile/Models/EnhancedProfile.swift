import Foundation
import SwiftUI

// MARK: - Enhanced User Profile
public final class EnhancedUserProfile: Identifiable, ObservableObject, Codable {
    // Basic Info
    public let id: String
    public var username: String
    public var displayName: String
    public var bio: String
    public var pronouns: String?
    public var website: String?
    public var email: String
    public var phoneNumber: String?
    
    // Profile Media
    public var profileImageURL: String
    public var coverImageURL: String?
    public var profileVideo: String? // Profile video like TikTok
    
    // Verification & Badges
    public var isVerified: Bool
    public var badges: [FlexBadge]
    public var tier: ProfileTier
    
    // Stats
    @Published public var followersCount: Int
    @Published public var followingCount: Int
    @Published public var postsCount: Int
    @Published public var reelsCount: Int
    @Published public var storiesCount: Int
    
    // Engagement Stats
    public var totalLikes: Int
    public var totalViews: Int
    public var totalShares: Int
    
    // Unique Features Stats
    @Published public var flexPoints: FlexPoints
    @Published public var auraScore: AuraScore
    @Published public var currentVibe: VibeType?
    @Published public var vibeStreak: Int
    
    // Circles & Social
    public var circles: [UserCircle]
    public var closeFriendsList: [String] // User IDs
    public var blockedUsers: [String]
    public var mutedUsers: [String]
    
    // Profile Customization
    public var profileTheme: ProfileTheme
    public var customBio: AttributedBio?
    public var linksInBio: [BioLink]
    public var featuredContent: [FeaturedContent]
    
    // Creator & Business
    public var profileCategory: ProfileCategory
    public var isCreator: Bool
    public var isBusiness: Bool
    public var businessCategory: String?
    public var contactButton: ContactButton?
    
    // Privacy Settings
    public var privacySettings: PrivacySettings
    public var isPrivate: Bool
    public var allowMessageFrom: MessagePrivacy
    public var showActivityStatus: Bool
    
    // Professional Dashboard
    public var professionalStats: ProfessionalStats?
    public var insights: ProfileInsights?
    
    // Monetization
    public var isPremium: Bool
    public var subscriptionTier: SubscriptionTier?
    public var creatorFundEligible: Bool
    public var monetizationEnabled: Bool
    
    // Metadata
    public let joinedDate: Date
    public var lastActive: Date
    public var location: String?
    public var birthday: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, username, displayName, bio, pronouns, website, email, phoneNumber
        case profileImageURL, coverImageURL, profileVideo
        case isVerified, badges, tier
        case followersCount, followingCount, postsCount, reelsCount, storiesCount
        case totalLikes, totalViews, totalShares
        case flexPoints, auraScore, currentVibe, vibeStreak
        case circles, closeFriendsList, blockedUsers, mutedUsers
        case profileTheme, customBio, linksInBio, featuredContent
        case profileCategory, isCreator, isBusiness, businessCategory, contactButton
        case privacySettings, isPrivate, allowMessageFrom, showActivityStatus
        case professionalStats, insights
        case isPremium, subscriptionTier, creatorFundEligible, monetizationEnabled
        case joinedDate, lastActive, location, birthday
    }
    
    public init(
        id: String = UUID().uuidString,
        username: String,
        displayName: String,
        bio: String = "",
        pronouns: String? = nil,
        website: String? = nil,
        email: String,
        phoneNumber: String? = nil,
        profileImageURL: String,
        coverImageURL: String? = nil,
        profileVideo: String? = nil,
        isVerified: Bool = false,
        badges: [FlexBadge] = [],
        tier: ProfileTier = .standard,
        followersCount: Int = 0,
        followingCount: Int = 0,
        postsCount: Int = 0,
        reelsCount: Int = 0,
        storiesCount: Int = 0,
        totalLikes: Int = 0,
        totalViews: Int = 0,
        totalShares: Int = 0,
        flexPoints: FlexPoints = FlexPoints(),
        auraScore: AuraScore = AuraScore(),
        currentVibe: VibeType? = nil,
        vibeStreak: Int = 0,
        circles: [UserCircle] = [],
        closeFriendsList: [String] = [],
        blockedUsers: [String] = [],
        mutedUsers: [String] = [],
        profileTheme: ProfileTheme = .default,
        customBio: AttributedBio? = nil,
        linksInBio: [BioLink] = [],
        featuredContent: [FeaturedContent] = [],
        profileCategory: ProfileCategory = .personal,
        isCreator: Bool = false,
        isBusiness: Bool = false,
        businessCategory: String? = nil,
        contactButton: ContactButton? = nil,
        privacySettings: PrivacySettings = PrivacySettings(),
        isPrivate: Bool = false,
        allowMessageFrom: MessagePrivacy = .everyone,
        showActivityStatus: Bool = true,
        professionalStats: ProfessionalStats? = nil,
        insights: ProfileInsights? = nil,
        isPremium: Bool = false,
        subscriptionTier: SubscriptionTier? = nil,
        creatorFundEligible: Bool = false,
        monetizationEnabled: Bool = false,
        joinedDate: Date = Date(),
        lastActive: Date = Date(),
        location: String? = nil,
        birthday: Date? = nil
    ) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.bio = bio
        self.pronouns = pronouns
        self.website = website
        self.email = email
        self.phoneNumber = phoneNumber
        self.profileImageURL = profileImageURL
        self.coverImageURL = coverImageURL
        self.profileVideo = profileVideo
        self.isVerified = isVerified
        self.badges = badges
        self.tier = tier
        self.followersCount = followersCount
        self.followingCount = followingCount
        self.postsCount = postsCount
        self.reelsCount = reelsCount
        self.storiesCount = storiesCount
        self.totalLikes = totalLikes
        self.totalViews = totalViews
        self.totalShares = totalShares
        self.flexPoints = flexPoints
        self.auraScore = auraScore
        self.currentVibe = currentVibe
        self.vibeStreak = vibeStreak
        self.circles = circles
        self.closeFriendsList = closeFriendsList
        self.blockedUsers = blockedUsers
        self.mutedUsers = mutedUsers
        self.profileTheme = profileTheme
        self.customBio = customBio
        self.linksInBio = linksInBio
        self.featuredContent = featuredContent
        self.profileCategory = profileCategory
        self.isCreator = isCreator
        self.isBusiness = isBusiness
        self.businessCategory = businessCategory
        self.contactButton = contactButton
        self.privacySettings = privacySettings
        self.isPrivate = isPrivate
        self.allowMessageFrom = allowMessageFrom
        self.showActivityStatus = showActivityStatus
        self.professionalStats = professionalStats
        self.insights = insights
        self.isPremium = isPremium
        self.subscriptionTier = subscriptionTier
        self.creatorFundEligible = creatorFundEligible
        self.monetizationEnabled = monetizationEnabled
        self.joinedDate = joinedDate
        self.lastActive = lastActive
        self.location = location
        self.birthday = birthday
    }
    
    // MARK: - Codable
    public required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        username = try container.decode(String.self, forKey: .username)
        displayName = try container.decode(String.self, forKey: .displayName)
        bio = try container.decode(String.self, forKey: .bio)
        pronouns = try container.decodeIfPresent(String.self, forKey: .pronouns)
        website = try container.decodeIfPresent(String.self, forKey: .website)
        email = try container.decode(String.self, forKey: .email)
        phoneNumber = try container.decodeIfPresent(String.self, forKey: .phoneNumber)
        profileImageURL = try container.decode(String.self, forKey: .profileImageURL)
        coverImageURL = try container.decodeIfPresent(String.self, forKey: .coverImageURL)
        profileVideo = try container.decodeIfPresent(String.self, forKey: .profileVideo)
        isVerified = try container.decode(Bool.self, forKey: .isVerified)
        badges = try container.decode([FlexBadge].self, forKey: .badges)
        tier = try container.decode(ProfileTier.self, forKey: .tier)
        followersCount = try container.decode(Int.self, forKey: .followersCount)
        followingCount = try container.decode(Int.self, forKey: .followingCount)
        postsCount = try container.decode(Int.self, forKey: .postsCount)
        reelsCount = try container.decode(Int.self, forKey: .reelsCount)
        storiesCount = try container.decode(Int.self, forKey: .storiesCount)
        totalLikes = try container.decode(Int.self, forKey: .totalLikes)
        totalViews = try container.decode(Int.self, forKey: .totalViews)
        totalShares = try container.decode(Int.self, forKey: .totalShares)
        flexPoints = try container.decode(FlexPoints.self, forKey: .flexPoints)
        auraScore = try container.decode(AuraScore.self, forKey: .auraScore)
        currentVibe = try container.decodeIfPresent(VibeType.self, forKey: .currentVibe)
        vibeStreak = try container.decode(Int.self, forKey: .vibeStreak)
        circles = try container.decode([UserCircle].self, forKey: .circles)
        closeFriendsList = try container.decode([String].self, forKey: .closeFriendsList)
        blockedUsers = try container.decode([String].self, forKey: .blockedUsers)
        mutedUsers = try container.decode([String].self, forKey: .mutedUsers)
        profileTheme = try container.decode(ProfileTheme.self, forKey: .profileTheme)
        customBio = try container.decodeIfPresent(AttributedBio.self, forKey: .customBio)
        linksInBio = try container.decode([BioLink].self, forKey: .linksInBio)
        featuredContent = try container.decode([FeaturedContent].self, forKey: .featuredContent)
        profileCategory = try container.decode(ProfileCategory.self, forKey: .profileCategory)
        isCreator = try container.decode(Bool.self, forKey: .isCreator)
        isBusiness = try container.decode(Bool.self, forKey: .isBusiness)
        businessCategory = try container.decodeIfPresent(String.self, forKey: .businessCategory)
        contactButton = try container.decodeIfPresent(ContactButton.self, forKey: .contactButton)
        privacySettings = try container.decode(PrivacySettings.self, forKey: .privacySettings)
        isPrivate = try container.decode(Bool.self, forKey: .isPrivate)
        allowMessageFrom = try container.decode(MessagePrivacy.self, forKey: .allowMessageFrom)
        showActivityStatus = try container.decode(Bool.self, forKey: .showActivityStatus)
        professionalStats = try container.decodeIfPresent(ProfessionalStats.self, forKey: .professionalStats)
        insights = try container.decodeIfPresent(ProfileInsights.self, forKey: .insights)
        isPremium = try container.decode(Bool.self, forKey: .isPremium)
        subscriptionTier = try container.decodeIfPresent(SubscriptionTier.self, forKey: .subscriptionTier)
        creatorFundEligible = try container.decode(Bool.self, forKey: .creatorFundEligible)
        monetizationEnabled = try container.decode(Bool.self, forKey: .monetizationEnabled)
        joinedDate = try container.decode(Date.self, forKey: .joinedDate)
        lastActive = try container.decode(Date.self, forKey: .lastActive)
        location = try container.decodeIfPresent(String.self, forKey: .location)
        birthday = try container.decodeIfPresent(Date.self, forKey: .birthday)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(username, forKey: .username)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(bio, forKey: .bio)
        try container.encodeIfPresent(pronouns, forKey: .pronouns)
        try container.encodeIfPresent(website, forKey: .website)
        try container.encode(email, forKey: .email)
        try container.encodeIfPresent(phoneNumber, forKey: .phoneNumber)
        try container.encode(profileImageURL, forKey: .profileImageURL)
        try container.encodeIfPresent(coverImageURL, forKey: .coverImageURL)
        try container.encodeIfPresent(profileVideo, forKey: .profileVideo)
        try container.encode(isVerified, forKey: .isVerified)
        try container.encode(badges, forKey: .badges)
        try container.encode(tier, forKey: .tier)
        try container.encode(followersCount, forKey: .followersCount)
        try container.encode(followingCount, forKey: .followingCount)
        try container.encode(postsCount, forKey: .postsCount)
        try container.encode(reelsCount, forKey: .reelsCount)
        try container.encode(storiesCount, forKey: .storiesCount)
        try container.encode(totalLikes, forKey: .totalLikes)
        try container.encode(totalViews, forKey: .totalViews)
        try container.encode(totalShares, forKey: .totalShares)
        try container.encode(flexPoints, forKey: .flexPoints)
        try container.encode(auraScore, forKey: .auraScore)
        try container.encodeIfPresent(currentVibe, forKey: .currentVibe)
        try container.encode(vibeStreak, forKey: .vibeStreak)
        try container.encode(circles, forKey: .circles)
        try container.encode(closeFriendsList, forKey: .closeFriendsList)
        try container.encode(blockedUsers, forKey: .blockedUsers)
        try container.encode(mutedUsers, forKey: .mutedUsers)
        try container.encode(profileTheme, forKey: .profileTheme)
        try container.encodeIfPresent(customBio, forKey: .customBio)
        try container.encode(linksInBio, forKey: .linksInBio)
        try container.encode(featuredContent, forKey: .featuredContent)
        try container.encode(profileCategory, forKey: .profileCategory)
        try container.encode(isCreator, forKey: .isCreator)
        try container.encode(isBusiness, forKey: .isBusiness)
        try container.encodeIfPresent(businessCategory, forKey: .businessCategory)
        try container.encodeIfPresent(contactButton, forKey: .contactButton)
        try container.encode(privacySettings, forKey: .privacySettings)
        try container.encode(isPrivate, forKey: .isPrivate)
        try container.encode(allowMessageFrom, forKey: .allowMessageFrom)
        try container.encode(showActivityStatus, forKey: .showActivityStatus)
        try container.encodeIfPresent(professionalStats, forKey: .professionalStats)
        try container.encodeIfPresent(insights, forKey: .insights)
        try container.encode(isPremium, forKey: .isPremium)
        try container.encodeIfPresent(subscriptionTier, forKey: .subscriptionTier)
        try container.encode(creatorFundEligible, forKey: .creatorFundEligible)
        try container.encode(monetizationEnabled, forKey: .monetizationEnabled)
        try container.encode(joinedDate, forKey: .joinedDate)
        try container.encode(lastActive, forKey: .lastActive)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encodeIfPresent(birthday, forKey: .birthday)
    }
}

// MARK: - Supporting Types

public enum ProfileTier: String, Codable {
    case standard = "Standard"
    case premium = "Premium"
    case creator = "Creator"
    case business = "Business"
    case verified = "Verified"
}

public enum ProfileCategory: String, Codable {
    case personal = "Personal"
    case creator = "Creator"
    case business = "Business"
    case publicFigure = "Public Figure"
}

public enum MessagePrivacy: String, Codable {
    case everyone = "Everyone"
    case following = "People I Follow"
    case friends = "Friends"
    case noOne = "No One"
}

public struct ProfileTheme: Codable {
    public var primaryColor: CodableColor
    public var secondaryColor: CodableColor
    public var backgroundType: BackgroundType
    
    public enum BackgroundType: String, Codable {
        case solid
        case gradient
        case image
        case video
    }
    
    public static var `default`: ProfileTheme {
        ProfileTheme(
            primaryColor: CodableColor(.blue),
            secondaryColor: CodableColor(.purple),
            backgroundType: .solid
        )
    }
    
    public init(primaryColor: CodableColor, secondaryColor: CodableColor, backgroundType: BackgroundType) {
        self.primaryColor = primaryColor
        self.secondaryColor = secondaryColor
        self.backgroundType = backgroundType
    }
}

public struct AttributedBio: Codable {
    public var text: String
    public var mentions: [String]
    public var hashtags: [String]
    public var emojis: [String]
    
    public init(text: String, mentions: [String] = [], hashtags: [String] = [], emojis: [String] = []) {
        self.text = text
        self.mentions = mentions
        self.hashtags = hashtags
        self.emojis = emojis
    }
}

public struct BioLink: Identifiable, Codable {
    public let id: String
    public var title: String
    public var url: String
    public var icon: String?
    public var order: Int
    
    public init(id: String = UUID().uuidString, title: String, url: String, icon: String? = nil, order: Int = 0) {
        self.id = id
        self.title = title
        self.url = url
        self.icon = icon
        self.order = order
    }
}

public struct FeaturedContent: Identifiable, Codable {
    public let id: String
    public var contentType: ContentType
    public var contentId: String
    public var thumbnailURL: String
    public var order: Int
    
    public enum ContentType: String, Codable {
        case post
        case reel
        case story
        case highlight
    }
    
    public init(id: String = UUID().uuidString, contentType: ContentType, contentId: String, thumbnailURL: String, order: Int = 0) {
        self.id = id
        self.contentType = contentType
        self.contentId = contentId
        self.thumbnailURL = thumbnailURL
        self.order = order
    }
}

public struct ContactButton: Codable {
    public var type: ContactType
    public var value: String
    
    public enum ContactType: String, Codable {
        case email = "Email"
        case phone = "Call"
        case website = "Visit Website"
        case booking = "Book"
        case reservation = "Reserve"
        case order = "Order"
    }
    
    public init(type: ContactType, value: String) {
        self.type = type
        self.value = value
    }
}

public struct PrivacySettings: Codable {
    public var showEmail: Bool
    public var showPhoneNumber: Bool
    public var showBirthday: Bool
    public var allowTagging: Bool
    public var allowMentions: Bool
    public var commentControl: CommentControl
    public var storyRepliesFrom: StoryReplyControl
    
    public enum CommentControl: String, Codable {
        case everyone
        case following
        case followers
        case off
    }
    
    public enum StoryReplyControl: String, Codable {
        case everyone
        case following
        case off
    }
    
    public init(
        showEmail: Bool = false,
        showPhoneNumber: Bool = false,
        showBirthday: Bool = false,
        allowTagging: Bool = true,
        allowMentions: Bool = true,
        commentControl: CommentControl = .everyone,
        storyRepliesFrom: StoryReplyControl = .everyone
    ) {
        self.showEmail = showEmail
        self.showPhoneNumber = showPhoneNumber
        self.showBirthday = showBirthday
        self.allowTagging = allowTagging
        self.allowMentions = allowMentions
        self.commentControl = commentControl
        self.storyRepliesFrom = storyRepliesFrom
    }
}

public struct ProfessionalStats: Codable {
    public var profileViews: Int
    public var profileVisits: Int
    public var websiteClicks: Int
    public var emailClicks: Int
    public var callClicks: Int
    public var averageEngagementRate: Double
    public var topAgeRange: String?
    public var topGender: String?
    public var topLocations: [String]
    
    public init(
        profileViews: Int = 0,
        profileVisits: Int = 0,
        websiteClicks: Int = 0,
        emailClicks: Int = 0,
        callClicks: Int = 0,
        averageEngagementRate: Double = 0,
        topAgeRange: String? = nil,
        topGender: String? = nil,
        topLocations: [String] = []
    ) {
        self.profileViews = profileViews
        self.profileVisits = profileVisits
        self.websiteClicks = websiteClicks
        self.emailClicks = emailClicks
        self.callClicks = callClicks
        self.averageEngagementRate = averageEngagementRate
        self.topAgeRange = topAgeRange
        self.topGender = topGender
        self.topLocations = topLocations
    }
}

public struct ProfileInsights: Codable {
    public var last7DaysFollowers: Int
    public var last7DaysLikes: Int
    public var last7DaysComments: Int
    public var last7DaysShares: Int
    public var last7DaysViews: Int
    public var growthRate: Double // percentage
    public var mostActiveTime: String?
    public var topPerformingContent: [String] // Content IDs
    
    public init(
        last7DaysFollowers: Int = 0,
        last7DaysLikes: Int = 0,
        last7DaysComments: Int = 0,
        last7DaysShares: Int = 0,
        last7DaysViews: Int = 0,
        growthRate: Double = 0,
        mostActiveTime: String? = nil,
        topPerformingContent: [String] = []
    ) {
        self.last7DaysFollowers = last7DaysFollowers
        self.last7DaysLikes = last7DaysLikes
        self.last7DaysComments = last7DaysComments
        self.last7DaysShares = last7DaysShares
        self.last7DaysViews = last7DaysViews
        self.growthRate = growthRate
        self.mostActiveTime = mostActiveTime
        self.topPerformingContent = topPerformingContent
    }
}

public enum SubscriptionTier: String, Codable {
    case free = "Free"
    case basic = "Basic" // $2.99/month
    case premium = "Premium" // $4.99/month
    case pro = "Pro" // $9.99/month
}

// MARK: - Mock Data
extension EnhancedUserProfile {
    public static var mockProfile: EnhancedUserProfile {
        EnhancedUserProfile(
            username: "sbkeonta_",
            displayName: "Shot By Keonta",
            bio: "📸 Videographer & Content Creator\n🎬 Bringing your vision to life\n📍 Flint, Michigan\n💼 Available for collabs",
            pronouns: "He/Him",
            website: "shotbykeonta.com",
            email: "shotbykeonta@gmail.com",
            profileImageURL: "user-profile-image",
            isVerified: true,
            badges: FlexPoints.mockFlexPoints.badges,
            tier: .creator,
            followersCount: 15234,
            followingCount: 892,
            postsCount: 1234,
            reelsCount: 456,
            storiesCount: 2341,
            totalLikes: 234567,
            totalViews: 1234567,
            totalShares: 12345,
            flexPoints: FlexPoints.mockFlexPoints,
            auraScore: AuraScore.mockAura,
            currentVibe: .hype,
            vibeStreak: 7,
            linksInBio: [
                BioLink(title: "Portfolio", url: "https://shotbykeonta.com", icon: "briefcase.fill"),
                BioLink(title: "YouTube", url: "https://youtube.com/@shotbykeonta", icon: "play.rectangle.fill"),
                BioLink(title: "Book a Session", url: "https://cal.com/shotbykeonta", icon: "calendar")
            ],
            profileCategory: .creator,
            isCreator: true,
            contactButton: ContactButton(type: .email, value: "shotbykeonta@gmail.com"),
            isPremium: true,
            subscriptionTier: .premium,
            creatorFundEligible: true,
            monetizationEnabled: true,
            location: "Flint, MI"
        )
    }
}

