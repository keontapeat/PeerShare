import SwiftUI
import Combine

struct MessagingView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var messagingViewModel = MessagingViewModel()
    @State private var selectedConversation: Conversation?
    @State private var showingNewMessage = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Premium Header
                messagingHeader
                
                // Conversations List
                conversationsList
            }
            .background(themeManager.background)
            .navigationBarHidden(true)
            .sheet(isPresented: $showingNewMessage) {
                NewMessageView()
            }
            .fullScreenCover(item: $selectedConversation) { conversation in
                ChatView(conversation: conversation)
            }
        }
    }
    
    // MARK: - Messaging Header
    private var messagingHeader: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                Text("Messages")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(themeManager.text)
                
                Spacer()
                
                HStack(spacing: 16) {
                    // Search button
                    Button(action: {
                        // Open search
                    }) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(themeManager.primary)
                            .frame(width: 44, height: 44)
                            .background(themeManager.primary.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    // New message button
                    Button(action: {
                        showingNewMessage = true
                    }) {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(themeManager.primary)
                            .clipShape(Circle())
                            .shadow(color: themeManager.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 50)
            .padding(.bottom, 20)
            
            // Active Status
            activeStatusBar
        }
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangularStyle())
        .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Active Status Bar
    private var activeStatusBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(messagingViewModel.activeUsers) { user in
                    Button(action: {
                        // Start conversation with user
                    }) {
                        VStack(spacing: 6) {
                            ZStack {
                                Image(user.effectiveProfileImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                                
                                // Online indicator
                                if user.effectiveIsOnline {
                                    Circle()
                                        .fill(Color.green)
                                        .frame(width: 18, height: 18)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white, lineWidth: 2)
                                        )
                                        .offset(x: 20, y: 20)
                                }
                            }
                            
                            Text(user.effectiveDisplayName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(themeManager.text)
                                .lineLimit(1)
                        }
                        .frame(width: 70)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 20)
    }
    
    // MARK: - Conversations List
    private var conversationsList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(messagingViewModel.conversations) { conversation in
                    ConversationRow(conversation: conversation) {
                        selectedConversation = conversation
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                }
            }
            .padding(.top, 16)
        }
        .refreshable {
            await messagingViewModel.refreshConversations()
        }
    }
}

// MARK: - Conversation Row
struct ConversationRow: View {
    let conversation: Conversation
    let onTap: () -> Void
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Profile image with online status
                ZStack {
                    Image(conversation.user.effectiveProfileImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(Circle())
                    
                    if conversation.user.effectiveIsOnline {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            )
                            .offset(x: 20, y: 20)
                    }
                }
                
                // Message content
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(conversation.user.effectiveDisplayName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(themeManager.text)
                        
                        if conversation.user.effectiveIsVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.blue)
                        }
                        
                        Spacer()
                        
                        Text(conversation.lastMessage.timestamp, style: .relative)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(themeManager.secondaryText)
                    }
                    
                    HStack {
                        // Typing indicator or last message
                        if conversation.isTyping {
                            TypingIndicator()
                        } else {
                            Text(conversation.lastMessage.content)
                                .font(.system(size: 14))
                                .foregroundColor(themeManager.secondaryText)
                                .lineLimit(1)
                        }
                        
                        Spacer()
                        
                        // Unread badge
                        if conversation.unreadCount > 0 {
                            ZStack {
                                Circle()
                                    .fill(themeManager.primary)
                                    .frame(width: 20, height: 20)
                                
                                Text("\(conversation.unreadCount)")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(themeManager.cardBackground)
            .background(themeManager.cardBackground)
            .clipShape(RoundedRectangularStyle())
            .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Chat View
struct ChatView: View {
    let conversation: Conversation
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var chatViewModel = ChatViewModel()
    @State private var messageText = ""
    @State private var isTyping = false
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Chat Header
            chatHeader
            
            // Messages
            messagesView
            
            // Input Area
            messageInputArea
        }
        .background(themeManager.background)
        .navigationBarHidden(true)
        .onAppear {
            chatViewModel.loadMessages(for: conversation)
        }
    }
    
    // MARK: - Chat Header
    private var chatHeader: some View {
        HStack {
            // Back button
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(themeManager.text)
            }
            
            // User info
            HStack(spacing: 12) {
                ZStack {
                    Image(conversation.user.effectiveProfileImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                    
                    if conversation.user.effectiveIsOnline {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 12, height: 12)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 1)
                            )
                            .offset(x: 14, y: 14)
                    }
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(conversation.user.effectiveDisplayName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                    
                    Text(conversation.user.effectiveIsOnline ? "Active now" : "Active 2h ago")
                        .font(.system(size: 12))
                        .foregroundColor(themeManager.secondaryText)
                }
            }
            
            Spacer()
            
            // Action buttons
            HStack(spacing: 16) {
                Button(action: {
                    // Voice call
                }) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(themeManager.primary)
                }
                
                Button(action: {
                    // Video call
                }) {
                    Image(systemName: "video.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(themeManager.primary)
                }
                
                Button(action: {
                    // More options
                }) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(themeManager.primary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangularStyle())
        .shadow(color: themeManager.shadow, radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Messages View
    private var messagesView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(chatViewModel.messages) { message in
                    MessageBubble(message: message)
                }
                
                // Typing indicator
                if isTyping {
                    HStack {
                        TypingIndicator()
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.vertical, 16)
        }
        .scrollDismissesKeyboard(.interactively)
    }
    
    // MARK: - Message Input Area
    private var messageInputArea: some View {
        HStack(spacing: 12) {
            // Attachment button
            Button(action: {
                // Show attachment options
            }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(themeManager.primary)
            }
            
            // Text input
            HStack(spacing: 8) {
                TextField("Message...", text: $messageText, axis: .vertical)
                    .textFieldStyle(PlainTextFieldStyle())
                    .focused($isTextFieldFocused)
                    .lineLimit(1...4)
                    .onChange(of: messageText) { _, newValue in
                        // Handle typing indicator
                        handleTypingIndicator()
                    }
                
                if !messageText.isEmpty {
                    Button(action: {
                        sendMessage()
                    }) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(themeManager.primary)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(themeManager.cardBackground)
            .clipShape(RoundedRectangularStyle())
            .shadow(color: themeManager.shadow, radius: 2, x: 0, y: 1)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(themeManager.background)
    }
    
    // MARK: - Helper Methods
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        
        let message = Message(
            id: UUID().uuidString,
            content: messageText,
            timestamp: Date(),
            isFromCurrentUser: true,
            type: .text
        )
        
        chatViewModel.sendMessage(message)
        messageText = ""
        isTyping = false
    }
    
    private func handleTypingIndicator() {
        isTyping = !messageText.isEmpty
        
        // Stop typing indicator after 2 seconds of no typing
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            if messageText.isEmpty {
                isTyping = false
            }
        }
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: Message
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        HStack {
            if message.isFromCurrentUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(themeManager.primary)
                        .clipShape(RoundedRectangularStyle())
                    
                    Text(message.timestamp, style: .time)
                        .font(.system(size: 12))
                        .foregroundColor(themeManager.secondaryText)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.content)
                        .font(.system(size: 16))
                        .foregroundColor(themeManager.text)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(themeManager.cardBackground)
                        .clipShape(RoundedRectangularStyle())
                    
                    Text(message.timestamp, style: .time)
                        .font(.system(size: 12))
                        .foregroundColor(themeManager.secondaryText)
                }
                
                Spacer()
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Typing Indicator
struct TypingIndicator: View {
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 4) {
            Text("Typing")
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
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - New Message View
struct NewMessageView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var searchText = ""
    @State private var selectedUsers: [User] = []
    
    var body: some View {
        NavigationView {
            VStack {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search users...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal, 20)
                
                // Users list
                List {
                    ForEach(User.mockMessagingUsers) { user in
                        UserRow(user: user) {
                            // Start conversation
                            dismiss()
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("New Message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct UserRow: View {
    let user: User
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                ZStack {
                    Image(user.effectiveProfileImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                    
                    if user.effectiveIsOnline {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                            )
                            .offset(x: 16, y: 16)
                    }
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(user.effectiveDisplayName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        if user.effectiveIsVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.blue)
                        }
                    }
                    
                    Text("@\(user.username)")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Supporting Types
struct Message: Identifiable {
    let id: String
    let content: String
    let timestamp: Date
    let isFromCurrentUser: Bool
    let type: MessageType
    
    enum MessageType {
        case text
        case image
        case video
        case voice
    }
}

struct Conversation: Identifiable {
    let id: String
    let user: User
    let lastMessage: Message
    let unreadCount: Int
    let isTyping: Bool
}

// MARK: - View Models
@MainActor
class MessagingViewModel: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var activeUsers: [User] = []
    
    init() {
        loadConversations()
        loadActiveUsers()
    }
    
    func refreshConversations() async {
        // Simulate network call
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        loadConversations()
    }
    
    private func loadConversations() {
        // Mock data using proper User model
        let mockUsers = User.mockMessagingUsers
        
        conversations = [
            Conversation(
                id: "1",
                user: mockUsers[0],
                lastMessage: Message(id: "1", content: "Hey! How's your day going?", timestamp: Date().addingTimeInterval(-300), isFromCurrentUser: false, type: .text),
                unreadCount: 2,
                isTyping: false
            ),
            Conversation(
                id: "2",
                user: mockUsers[1],
                lastMessage: Message(id: "2", content: "Thanks for the amazing photos!", timestamp: Date().addingTimeInterval(-3600), isFromCurrentUser: true, type: .text),
                unreadCount: 0,
                isTyping: false
            )
        ]
    }
    
    private func loadActiveUsers() {
        // Mock data using proper User model
        activeUsers = User.mockMessagingUsers
    }
}

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    
    func loadMessages(for conversation: Conversation) {
        // Mock messages
        messages = [
            Message(id: "1", content: "Hey! How's your day going?", timestamp: Date().addingTimeInterval(-3600), isFromCurrentUser: false, type: .text),
            Message(id: "2", content: "Pretty good! Just finished editing some photos. How about you?", timestamp: Date().addingTimeInterval(-3500), isFromCurrentUser: true, type: .text),
            Message(id: "3", content: "Nice! I'd love to see them sometime", timestamp: Date().addingTimeInterval(-3400), isFromCurrentUser: false, type: .text),
            Message(id: "4", content: "Of course! I'll send them over later", timestamp: Date().addingTimeInterval(-3300), isFromCurrentUser: true, type: .text)
        ]
    }
    
    func sendMessage(_ message: Message) {
        messages.append(message)
    }
}

// MARK: - Extensions
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct RoundedRectangularStyle: Shape {
    func path(in rect: CGRect) -> Path {
        let roundedRect =  UIBezierPath(roundedRect: rect, cornerRadius: 20)
        return Path(roundedRect.cgPath)
    }
}

#if DEBUG
struct MessagingView_Previews: PreviewProvider {
    static var previews: some View {
        MessagingView()
            .environmentObject(ThemeManager.shared)
    }
}
#endif