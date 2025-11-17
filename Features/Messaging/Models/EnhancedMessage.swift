import Foundation
import SwiftUI

// MARK: - Enhanced Message Model
public struct EnhancedMessage: Identifiable, Codable {
    public let id: String
    public let conversationId: String
    public let senderId: String
    public let senderName: String
    public let senderImageURL: String
    public var content: String
    public let timestamp: Date
    public var isRead: Bool
    public var isDelivered: Bool
    public let type: MessageType
    
    // Rich Media
    public var mediaItems: [MessageMedia]
    public var voiceNote: VoiceNote?
    public var replyTo: String? // Message ID being replied to
    
    // Reactions
    public var reactions: [String: [String]] // Emoji: [UserIDs]
    
    // Encryption
    public var isEncrypted: Bool
    public var encryptionKeyId: String?
    
    // Status
    public var isEdited: Bool
    public var editedAt: Date?
    public var isDeleted: Bool
    public var deletedAt: Date?
    
    // Link Preview
    public var linkPreview: MessageLinkPreview?
    
    // Location
    public var location: MessageLocation?
    
    // Forwarded
    public var forwardedFrom: String?
    public var forwardCount: Int
    
    public init(
        id: String = UUID().uuidString,
        conversationId: String,
        senderId: String,
        senderName: String,
        senderImageURL: String,
        content: String,
        timestamp: Date = Date(),
        isRead: Bool = false,
        isDelivered: Bool = false,
        type: MessageType = .text,
        mediaItems: [MessageMedia] = [],
        voiceNote: VoiceNote? = nil,
        replyTo: String? = nil,
        reactions: [String: [String]] = [:],
        isEncrypted: Bool = true,
        encryptionKeyId: String? = nil,
        isEdited: Bool = false,
        editedAt: Date? = nil,
        isDeleted: Bool = false,
        deletedAt: Date? = nil,
        linkPreview: MessageLinkPreview? = nil,
        location: MessageLocation? = nil,
        forwardedFrom: String? = nil,
        forwardCount: Int = 0
    ) {
        self.id = id
        self.conversationId = conversationId
        self.senderId = senderId
        self.senderName = senderName
        self.senderImageURL = senderImageURL
        self.content = content
        self.timestamp = timestamp
        self.isRead = isRead
        self.isDelivered = isDelivered
        self.type = type
        self.mediaItems = mediaItems
        self.voiceNote = voiceNote
        self.replyTo = replyTo
        self.reactions = reactions
        self.isEncrypted = isEncrypted
        self.encryptionKeyId = encryptionKeyId
        self.isEdited = isEdited
        self.editedAt = editedAt
        self.isDeleted = isDeleted
        self.deletedAt = deletedAt
        self.linkPreview = linkPreview
        self.location = location
        self.forwardedFrom = forwardedFrom
        self.forwardCount = forwardCount
    }
}

// MARK: - Message Type
public enum MessageType: String, Codable {
    case text
    case image
    case video
    case voice
    case audio
    case file
    case gif
    case sticker
    case location
    case contact
    case poll
    case payment
    case call
}

// MARK: - Message Media
public struct MessageMedia: Identifiable, Codable {
    public let id: String
    public let type: MediaType
    public let url: String
    public let thumbnailURL: String?
    public var caption: String?
    public let width: CGFloat?
    public let height: CGFloat?
    public let duration: TimeInterval? // For video/audio
    public let fileSize: Int64?
    public let fileName: String?
    
    public enum MediaType: String, Codable {
        case image
        case video
        case gif
        case file
        case audio
    }
    
    public init(
        id: String = UUID().uuidString,
        type: MediaType,
        url: String,
        thumbnailURL: String? = nil,
        caption: String? = nil,
        width: CGFloat? = nil,
        height: CGFloat? = nil,
        duration: TimeInterval? = nil,
        fileSize: Int64? = nil,
        fileName: String? = nil
    ) {
        self.id = id
        self.type = type
        self.url = url
        self.thumbnailURL = thumbnailURL
        self.caption = caption
        self.width = width
        self.height = height
        self.duration = duration
        self.fileSize = fileSize
        self.fileName = fileName
    }
}

// MARK: - Voice Note
public struct VoiceNote: Codable {
    public let url: String
    public let duration: TimeInterval
    public let waveformData: [Float]
    public let isListened: Bool
    
    public init(url: String, duration: TimeInterval, waveformData: [Float] = [], isListened: Bool = false) {
        self.url = url
        self.duration = duration
        self.waveformData = waveformData
        self.isListened = isListened
    }
}

// MARK: - Message Link Preview
public struct MessageLinkPreview: Codable {
    public let url: String
    public let title: String
    public let description: String?
    public let imageURL: String?
    public let favicon: String?
    
    public init(url: String, title: String, description: String? = nil, imageURL: String? = nil, favicon: String? = nil) {
        self.url = url
        self.title = title
        self.description = description
        self.imageURL = imageURL
        self.favicon = favicon
    }
}

// MARK: - Message Location
public struct MessageLocation: Codable {
    public let latitude: Double
    public let longitude: Double
    public let name: String?
    public let address: String?
    
    public init(latitude: Double, longitude: Double, name: String? = nil, address: String? = nil) {
        self.latitude = latitude
        self.longitude = longitude
        self.name = name
        self.address = address
    }
}

// MARK: - Enhanced Conversation
public struct EnhancedConversation: Identifiable, Codable {
    public let id: String
    public var participants: [ConversationParticipant]
    public var lastMessage: EnhancedMessage?
    public let createdAt: Date
    public var updatedAt: Date
    
    // Group Chat
    public var isGroupChat: Bool
    public var groupName: String?
    public var groupImageURL: String?
    public var groupDescription: String?
    public var adminIds: [String]
    
    // Settings
    public var isMuted: Bool
    public var isPinned: Bool
    public var isArchived: Bool
    public var isBlocked: Bool
    public var customEmoji: String?
    public var theme: ChatTheme?
    public var nickname: String?
    
    // Encryption
    public var isEncrypted: Bool
    public var encryptionType: EncryptionType
    
    // Typing & Status
    public var typingUserIds: [String]
    public var unreadCount: Int
    
    // Message Requests
    public var isMessageRequest: Bool
    public var requestedAt: Date?
    
    public init(
        id: String = UUID().uuidString,
        participants: [ConversationParticipant],
        lastMessage: EnhancedMessage? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isGroupChat: Bool = false,
        groupName: String? = nil,
        groupImageURL: String? = nil,
        groupDescription: String? = nil,
        adminIds: [String] = [],
        isMuted: Bool = false,
        isPinned: Bool = false,
        isArchived: Bool = false,
        isBlocked: Bool = false,
        customEmoji: String? = nil,
        theme: ChatTheme? = nil,
        nickname: String? = nil,
        isEncrypted: Bool = true,
        encryptionType: EncryptionType = .endToEnd,
        typingUserIds: [String] = [],
        unreadCount: Int = 0,
        isMessageRequest: Bool = false,
        requestedAt: Date? = nil
    ) {
        self.id = id
        self.participants = participants
        self.lastMessage = lastMessage
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isGroupChat = isGroupChat
        self.groupName = groupName
        self.groupImageURL = groupImageURL
        self.groupDescription = groupDescription
        self.adminIds = adminIds
        self.isMuted = isMuted
        self.isPinned = isPinned
        self.isArchived = isArchived
        self.isBlocked = isBlocked
        self.customEmoji = customEmoji
        self.theme = theme
        self.nickname = nickname
        self.isEncrypted = isEncrypted
        self.encryptionType = encryptionType
        self.typingUserIds = typingUserIds
        self.unreadCount = unreadCount
        self.isMessageRequest = isMessageRequest
        self.requestedAt = requestedAt
    }
}

// MARK: - Conversation Participant
public struct ConversationParticipant: Identifiable, Codable {
    public let id: String
    public let userId: String
    public let joinedAt: Date
    public var lastReadMessageId: String?
    public var lastReadAt: Date?
    public var role: ParticipantRole
    public var isMuted: Bool
    
    public enum ParticipantRole: String, Codable {
        case admin
        case moderator
        case member
    }
    
    public init(
        id: String = UUID().uuidString,
        userId: String,
        joinedAt: Date = Date(),
        lastReadMessageId: String? = nil,
        lastReadAt: Date? = nil,
        role: ParticipantRole = .member,
        isMuted: Bool = false
    ) {
        self.id = id
        self.userId = userId
        self.joinedAt = joinedAt
        self.lastReadMessageId = lastReadMessageId
        self.lastReadAt = lastReadAt
        self.role = role
        self.isMuted = isMuted
    }
}

// MARK: - Chat Theme
public struct ChatTheme: Codable {
    public var backgroundColor: CodableColor
    public var primaryColor: CodableColor
    public var bubbleColors: [CodableColor]
    public var emojiIcon: String?
    
    public init(
        backgroundColor: CodableColor = CodableColor(.black),
        primaryColor: CodableColor = CodableColor(.blue),
        bubbleColors: [CodableColor] = [CodableColor(.blue), CodableColor(.purple)],
        emojiIcon: String? = nil
    ) {
        self.backgroundColor = backgroundColor
        self.primaryColor = primaryColor
        self.bubbleColors = bubbleColors
        self.emojiIcon = emojiIcon
    }
    
    public static let `default` = ChatTheme()
    public static let ocean = ChatTheme(
        bubbleColors: [CodableColor(.cyan), CodableColor(.blue)]
    )
    public static let sunset = ChatTheme(
        bubbleColors: [CodableColor(.orange), CodableColor(.pink)]
    )
    public static let forest = ChatTheme(
        bubbleColors: [CodableColor(.green), CodableColor(.teal)]
    )
}

// MARK: - Encryption Type
public enum EncryptionType: String, Codable {
    case none
    case endToEnd // Default
    case vanish // Disappearing messages
}

// MARK: - Call
public struct Call: Identifiable, Codable {
    public let id: String
    public let conversationId: String
    public let callerId: String
    public let callerName: String
    public let type: CallType
    public let status: CallStatus
    public let startTime: Date
    public var endTime: Date?
    public var duration: TimeInterval?
    public var participantIds: [String]
    public var isVideoEnabled: Bool
    public var isAudioEnabled: Bool
    public var recordingURL: String?
    
    public enum CallType: String, Codable {
        case voice
        case video
        case group
    }
    
    public enum CallStatus: String, Codable {
        case ringing
        case active
        case ended
        case missed
        case declined
        case failed
    }
    
    public init(
        id: String = UUID().uuidString,
        conversationId: String,
        callerId: String,
        callerName: String,
        type: CallType,
        status: CallStatus = .ringing,
        startTime: Date = Date(),
        endTime: Date? = nil,
        duration: TimeInterval? = nil,
        participantIds: [String] = [],
        isVideoEnabled: Bool = true,
        isAudioEnabled: Bool = true,
        recordingURL: String? = nil
    ) {
        self.id = id
        self.conversationId = conversationId
        self.callerId = callerId
        self.callerName = callerName
        self.type = type
        self.status = status
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.participantIds = participantIds
        self.isVideoEnabled = isVideoEnabled
        self.isAudioEnabled = isAudioEnabled
        self.recordingURL = recordingURL
    }
}

// MARK: - Message Poll
public struct MessagePoll: Codable {
    public let question: String
    public var options: [PollOption]
    public let createdBy: String
    public let expiresAt: Date?
    public var allowMultipleVotes: Bool
    public var isAnonymous: Bool
    public var totalVotes: Int
    
    public struct PollOption: Identifiable, Codable {
        public let id: String
        public let text: String
        public var votes: Int
        public var voterIds: [String]
        
        public init(id: String = UUID().uuidString, text: String, votes: Int = 0, voterIds: [String] = []) {
            self.id = id
            self.text = text
            self.votes = votes
            self.voterIds = voterIds
        }
    }
    
    public init(
        question: String,
        options: [PollOption],
        createdBy: String,
        expiresAt: Date? = nil,
        allowMultipleVotes: Bool = false,
        isAnonymous: Bool = false,
        totalVotes: Int = 0
    ) {
        self.question = question
        self.options = options
        self.createdBy = createdBy
        self.expiresAt = expiresAt
        self.allowMultipleVotes = allowMultipleVotes
        self.isAnonymous = isAnonymous
        self.totalVotes = totalVotes
    }
}

