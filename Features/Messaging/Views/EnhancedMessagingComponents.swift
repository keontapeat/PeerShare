import SwiftUI
import AVKit

// MARK: - Enhanced Message Bubble
struct EnhancedMessageBubble: View {
    let message: EnhancedMessage
    let isFromCurrentUser: Bool
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showReactions = false
    @State private var showActions = false
    
    var body: some View {
        VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
            if let replyTo = message.replyTo {
                ReplyPreview(messageId: replyTo)
                    .padding(.bottom, 4)
            }
            
            if message.isDeleted {
                deletedMessageView
            } else {
                messageContentView
            }
            
            // Reactions
            if !message.reactions.isEmpty {
                ReactionsView(reactions: message.reactions)
                    .padding(.top, 2)
            }
            
            // Timestamp & Status
            messageFooter
        }
        .contextMenu {
            messageContextMenu
        }
        .padding(.horizontal, 16)
    }
    
    private var messageContentView: some View {
        Group {
            switch message.type {
            case .text:
                textMessageView
            case .image:
                imageMessageView
            case .video:
                videoMessageView
            case .voice:
                voiceMessageView
            case .audio:
                audioMessageView
            case .file:
                fileMessageView
            case .gif:
                gifMessageView
            case .sticker:
                stickerMessageView
            case .location:
                locationMessageView
            case .poll:
                pollMessageView
            default:
                textMessageView
            }
        }
    }
    
    // MARK: - Text Message
    private var textMessageView: some View {
        VStack(alignment: .leading, spacing: 4) {
            if message.forwardedFrom != nil {
                ForwardedIndicator(count: message.forwardCount)
            }
            
            Text(message.content)
                .font(.system(size: 16))
                .foregroundColor(isFromCurrentUser ? .white : themeManager.text)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            
            if let linkPreview = message.linkPreview {
                LinkPreviewCard(preview: linkPreview)
            }
        }
        .background(isFromCurrentUser ? themeManager.primary : themeManager.cardBackground)
        .clipShape(MessageBubbleShape(isFromCurrentUser: isFromCurrentUser))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Image Message
    private var imageMessageView: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !message.mediaItems.isEmpty {
                TabView {
                    ForEach(message.mediaItems) { media in
                        if media.type == .image {
                            AsyncImage(url: URL(string: media.url)) { image in
                                image
                                    .resizable()
                                    .scaledToFill()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(maxWidth: 280, maxHeight: 350)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .tabViewStyle(.page)
                .frame(height: 350)
            }
            
            if !message.content.isEmpty {
                Text(message.content)
                    .font(.system(size: 14))
                    .foregroundColor(isFromCurrentUser ? .white : themeManager.text)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
            }
        }
        .background(isFromCurrentUser ? themeManager.primary.opacity(0.9) : themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Voice Message
    private var voiceMessageView: some View {
        HStack(spacing: 12) {
            Button(action: {
                // Play voice note
            }) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(isFromCurrentUser ? .white : themeManager.primary)
            }
            
            if let voiceNote = message.voiceNote {
                // Waveform
                VoiceWaveform(waveformData: voiceNote.waveformData)
                    .frame(height: 40)
                
                Text(formatDuration(voiceNote.duration))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isFromCurrentUser ? .white.opacity(0.8) : themeManager.secondaryText)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(isFromCurrentUser ? themeManager.primary : themeManager.cardBackground)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - File Message
    private var fileMessageView: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let media = message.mediaItems.first {
                HStack(spacing: 12) {
                    Image(systemName: "doc.fill")
                        .font(.system(size: 32))
                        .foregroundColor(isFromCurrentUser ? .white : themeManager.primary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(media.fileName ?? "File")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(isFromCurrentUser ? .white : themeManager.text)
                        
                        if let fileSize = media.fileSize {
                            Text(formatFileSize(fileSize))
                                .font(.system(size: 12))
                                .foregroundColor(isFromCurrentUser ? .white.opacity(0.8) : themeManager.secondaryText)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 24))
                        .foregroundColor(isFromCurrentUser ? .white : themeManager.primary)
                }
                .padding(16)
            }
        }
        .background(isFromCurrentUser ? themeManager.primary : themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Location Message
    private var locationMessageView: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let location = message.location {
                // Map preview (static for now)
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 150)
                    .overlay(
                        Image(systemName: "map.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    if let name = location.name {
                        Text(name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(themeManager.text)
                    }
                    
                    if let address = location.address {
                        Text(address)
                            .font(.system(size: 12))
                            .foregroundColor(themeManager.secondaryText)
                    }
                    
                    Text("Lat: \(location.latitude), Long: \(location.longitude)")
                        .font(.system(size: 10))
                        .foregroundColor(themeManager.secondaryText)
                }
                .padding(12)
            }
        }
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Poll Message
    private var pollMessageView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📊 Poll")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(themeManager.secondaryText)
            
            Text(message.content)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(themeManager.text)
            
            // Poll options would go here
            Text("Poll options coming soon...")
                .font(.system(size: 14))
                .foregroundColor(themeManager.secondaryText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Placeholder Views
    private var videoMessageView: some View {
        textMessageView // Placeholder
    }
    
    private var audioMessageView: some View {
        voiceMessageView // Similar to voice
    }
    
    private var gifMessageView: some View {
        imageMessageView // Similar to image
    }
    
    private var stickerMessageView: some View {
        imageMessageView // Similar to image
    }
    
    // MARK: - Deleted Message
    private var deletedMessageView: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.gray)
            Text("This message was deleted")
                .font(.system(size: 14, style: .italic))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Message Footer
    private var messageFooter: some View {
        HStack(spacing: 4) {
            if message.isEdited {
                Text("Edited")
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
            }
            
            Text(message.timestamp, style: .time)
                .font(.system(size: 10))
                .foregroundColor(.gray)
            
            if isFromCurrentUser {
                Image(systemName: message.isRead ? "checkmark.circle.fill" : message.isDelivered ? "checkmark.circle" : "clock")
                    .font(.system(size: 10))
                    .foregroundColor(message.isRead ? .blue : .gray)
            }
            
            if message.isEncrypted {
                Image(systemName: "lock.fill")
                    .font(.system(size: 8))
                    .foregroundColor(.gray)
            }
        }
    }
    
    // MARK: - Context Menu
    private var messageContextMenu: some View {
        Group {
            Button(action: {
                // Reply
            }) {
                Label("Reply", systemImage: "arrowshape.turn.up.left")
            }
            
            Button(action: {
                // Forward
            }) {
                Label("Forward", systemImage: "arrowshape.turn.up.right")
            }
            
            Button(action: {
                // Copy
            }) {
                Label("Copy", systemImage: "doc.on.doc")
            }
            
            if isFromCurrentUser {
                Button(action: {
                    // Edit
                }) {
                    Label("Edit", systemImage: "pencil")
                }
                
                Button(role: .destructive, action: {
                    // Delete
                }) {
                    Label("Delete", systemImage: "trash")
                }
            }
            
            Button(action: {
                // React
                showReactions.toggle()
            }) {
                Label("React", systemImage: "face.smiling")
            }
        }
    }
    
    // MARK: - Helper Methods
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private func formatFileSize(_ bytes: Int64) -> String {
        let kb = Double(bytes) / 1024
        let mb = kb / 1024
        
        if mb >= 1 {
            return String(format: "%.1f MB", mb)
        } else {
            return String(format: "%.1f KB", kb)
        }
    }
}

// MARK: - Message Bubble Shape
struct MessageBubbleShape: Shape {
    let isFromCurrentUser: Bool
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: isFromCurrentUser ?
                [.topLeft, .topRight, .bottomLeft] :
                [.topLeft, .topRight, .bottomRight],
            cornerRadii: CGSize(width: 18, height: 18)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Reactions View
struct ReactionsView: View {
    let reactions: [String: [String]]
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(reactions.keys.sorted()), id: \.self) { emoji in
                if let userIds = reactions[emoji] {
                    HStack(spacing: 2) {
                        Text(emoji)
                            .font(.system(size: 12))
                        Text("\(userIds.count)")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.2))
                    .clipShape(Capsule())
                }
            }
        }
    }
}

// MARK: - Reply Preview
struct ReplyPreview: View {
    let messageId: String
    
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Color.blue)
                .frame(width: 3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Replying to message")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.blue)
                
                Text("Original message preview...")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Forwarded Indicator
struct ForwardedIndicator: View {
    let count: Int
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "arrowshape.turn.up.right.fill")
                .font(.system(size: 10))
            Text("Forwarded\(count > 1 ? " (\(count)x)" : "")")
                .font(.system(size: 11))
        }
        .foregroundColor(.secondary)
        .padding(.bottom, 4)
    }
}

// MARK: - Link Preview Card
struct LinkPreviewCard: View {
    let preview: MessageLinkPreview
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let imageURL = preview.imageURL {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Rectangle().fill(Color.gray.opacity(0.2))
                }
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(preview.title)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(2)
                
                if let description = preview.description {
                    Text(description)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Text(preview.url)
                    .font(.system(size: 10))
                    .foregroundColor(.blue)
                    .lineLimit(1)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Voice Waveform
struct VoiceWaveform: View {
    let waveformData: [Float]
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 2) {
                ForEach(0..<min(waveformData.count, 40), id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.8))
                        .frame(width: 3, height: CGFloat(waveformData[index]) * geometry.size.height)
                }
            }
        }
    }
}

// MARK: - Group Chat Header
struct GroupChatHeader: View {
    let conversation: EnhancedConversation
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 8) {
            // Group Image
            if let imageURL = conversation.groupImageURL {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image.resizable()
                } placeholder: {
                    Image(systemName: "person.3.fill")
                        .foregroundColor(.gray)
                }
                .frame(width: 60, height: 60)
                .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "person.3.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 24))
                }
            }
            
            // Group Name
            Text(conversation.groupName ?? "Group Chat")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(themeManager.text)
            
            // Participants Count
            Text("\(conversation.participants.count) members")
                .font(.system(size: 14))
                .foregroundColor(themeManager.secondaryText)
        }
        .padding()
    }
}

// MARK: - Typing Indicator (Enhanced)
struct EnhancedTypingIndicator: View {
    let typingUserNames: [String]
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 8) {
            if !typingUserNames.isEmpty {
                Text(typingText)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                
                HStack(spacing: 2) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color.secondary)
                            .frame(width: 4, height: 4)
                            .scaleEffect(isAnimating ? 1.0 : 0.5)
                            .animation(
                                .easeInOut(duration: 0.6)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.2),
                                value: isAnimating
                            )
                    }
                }
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
    
    private var typingText: String {
        switch typingUserNames.count {
        case 1:
            return "\(typingUserNames[0]) is typing"
        case 2:
            return "\(typingUserNames[0]) and \(typingUserNames[1]) are typing"
        default:
            return "Several people are typing"
        }
    }
}

// MARK: - Call Button
struct CallButton: View {
    let type: Call.CallType
    let action: () -> Void
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: iconName)
                    .font(.system(size: 16, weight: .medium))
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: gradientColors,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(Capsule())
            .shadow(color: gradientColors[0].opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }
    
    private var iconName: String {
        switch type {
        case .voice:
            return "phone.fill"
        case .video:
            return "video.fill"
        case .group:
            return "person.3.fill"
        }
    }
    
    private var label: String {
        switch type {
        case .voice:
            return "Voice Call"
        case .video:
            return "Video Call"
        case .group:
            return "Group Call"
        }
    }
    
    private var gradientColors: [Color] {
        switch type {
        case .voice:
            return [.green, .teal]
        case .video:
            return [.blue, .purple]
        case .group:
            return [.orange, .pink]
        }
    }
}

// MARK: - Encryption Badge
struct EncryptionBadge: View {
    let type: EncryptionType
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 10))
            Text(label)
                .font(.system(size: 10, weight: .medium))
        }
        .foregroundColor(.green)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.green.opacity(0.1))
        .clipShape(Capsule())
    }
    
    private var label: String {
        switch type {
        case .none:
            return "Not Encrypted"
        case .endToEnd:
            return "End-to-End Encrypted"
        case .vanish:
            return "Vanishing Messages"
        }
    }
}

