import SwiftUI

struct ActivityView: View {
    @StateObject private var viewModel = ActivityViewModel()
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showingCreatePost = false
    @State private var selectedFilter: ActivityFilter = .all
    @State private var showingFilters = false
    @State private var searchText = ""
    @State private var scrollOffset: CGFloat = 0
    @State private var showingSettings = false
    @State private var selectedActivity: ActivityItem?
    @State private var isRefreshing = false
    
    private let hapticFeedback = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        themeManager.background,
                        themeManager.background.opacity(0.95)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Modern Header
                    modernHeader
                    
                    // Search and Filters
                    searchAndFiltersSection
                    
                    // Activity List
                    activityList
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingCreatePost) {
                CreatePostView()
                    .environmentObject(themeManager)
            }
            .sheet(isPresented: $showingSettings) {
                ActivitySettingsView()
            }
            .sheet(item: $selectedActivity) { activity in
                ActivityDetailView(activity: activity)
            }
        }
    }
    
    // MARK: - Modern Header
    private var modernHeader: some View {
        VStack(spacing: 0) {
            // Top bar with title and actions
            HStack {
                // Title with unread badge
                HStack(spacing: 12) {
                    Text("Activity")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(themeManager.text)
                    
                    if viewModel.unreadCount > 0 {
                        ZStack {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 24, height: 24)
                            
                            Text("\(viewModel.unreadCount)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(viewModel.unreadCount > 0 ? 1.1 : 0.8)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: viewModel.unreadCount)
                    }
                }
                
                Spacer()
                
                // Action buttons
                HStack(spacing: 16) {
                    // Create Post Button
                    Button(action: {
                        showingCreatePost = true
                        hapticFeedback.impactOccurred()
                    }) {
                        ZStack {
                            Circle()
                                .fill(themeManager.primary)
                                .frame(width: 44, height: 44)
                                .shadow(color: themeManager.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                            
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(showingCreatePost ? 0.95 : 1.0)
                        .animation(.easeInOut(duration: 0.1), value: showingCreatePost)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Settings Menu
                    Menu {
                        Button(action: {
                            withAnimation(.spring()) {
                                viewModel.markAllAsRead()
                            }
                            hapticFeedback.impactOccurred()
                        }) {
                            Label("Mark All as Read", systemImage: "checkmark.circle")
                        }
                        
                        Button(action: {
                            showingFilters.toggle()
                            hapticFeedback.impactOccurred()
                        }) {
                            Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                        }
                        
                        Button(action: { showingSettings = true }) {
                            Label("Settings", systemImage: "gearshape")
                        }
                        
                        Button(action: {
                            Task {
                                await viewModel.loadActivities()
                            }
                        }) {
                            Label("Refresh", systemImage: "arrow.clockwise")
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(themeManager.cardBackground)
                                .frame(width: 44, height: 44)
                                .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
                            
                            Image(systemName: "ellipsis")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(themeManager.text)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 50)
            .padding(.bottom, 20)
            
            // Quick stats
            if !viewModel.activities.isEmpty {
                quickStatsSection
            }
        }
        .background(themeManager.cardBackground)
        .clipShape(
            .rect(
                topLeadingRadius: 0,
                bottomLeadingRadius: 25,
                bottomTrailingRadius: 25,
                topTrailingRadius: 0
            )
        )
        .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        HStack(spacing: 20) {
            StatCard(
                title: "Total",
                value: "\(viewModel.activities.count)",
                icon: "bell",
                color: .blue
            )
            
            StatCard(
                title: "Unread",
                value: "\(viewModel.unreadCount)",
                icon: "bell.badge",
                color: .red
            )
            
            StatCard(
                title: "Today",
                value: "\(todayActivitiesCount)",
                icon: "calendar",
                color: .green
            )
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
    
    // MARK: - Search and Filters Section
    private var searchAndFiltersSection: some View {
        VStack(spacing: 16) {
            // Search Bar
            HStack(spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(themeManager.secondaryText)
                    
                    TextField("Search activities...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .font(.system(size: 16))
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                searchText = ""
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(themeManager.secondaryText)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(themeManager.cardBackground)
                .cornerRadius(25)
                .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
                
                // Filter Button
                Button(action: {
                    withAnimation(.spring()) {
                        showingFilters.toggle()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(showingFilters ? themeManager.primary : themeManager.cardBackground)
                            .frame(width: 48, height: 48)
                            .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
                        
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(showingFilters ? .white : themeManager.text)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            // Filters Row
            if showingFilters {
                filterRow
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
    
    // MARK: - Filter Row
    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(ActivityFilter.allCases, id: \.self) { filter in
                    Button(action: {
                        withAnimation(.spring()) {
                            selectedFilter = filter
                        }
                        hapticFeedback.impactOccurred()
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: filter.icon)
                                .font(.system(size: 14, weight: .medium))
                            
                            Text(filter.title)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(selectedFilter == filter ? .white : themeManager.text)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            selectedFilter == filter ? 
                            themeManager.primary : 
                            themeManager.cardBackground
                        )
                        .cornerRadius(20)
                        .shadow(color: themeManager.shadow, radius: 2, x: 0, y: 1)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
    }
    
    // MARK: - Activity List
    private var activityList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(filteredActivities) { activity in
                    ModernActivityCard(activity: activity) {
                        selectedActivity = activity
                    } onMarkAsRead: {
                        withAnimation(.spring()) {
                            viewModel.markAsRead(activity)
                        }
                    } onAction: { actionType in
                        handleActivityAction(activity, actionType)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                }
                
                // Loading indicator
                if isRefreshing {
                    HStack {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.2)
                            .padding(.vertical, 20)
                        Spacer()
                    }
                }
                
                // Empty state
                if filteredActivities.isEmpty {
                    emptyStateView
                        .padding(.top, 100)
                }
                
                // Bottom padding
                Color.clear
                    .frame(height: 100)
            }
            .padding(.top, 16)
        }
        .refreshable {
            await refreshActivities()
        }
        .background(Color.clear)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(themeManager.primary.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "bell.slash")
                    .font(.system(size: 40, weight: .light))
                    .foregroundColor(themeManager.primary)
            }
            
            VStack(spacing: 8) {
                Text("No Activities")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Text("When people interact with your content,\nyou'll see it here.")
                    .font(.system(size: 16))
                    .foregroundColor(themeManager.secondaryText)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                Task {
                    await viewModel.loadActivities()
                }
            }) {
                Text("Refresh")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(themeManager.primary)
                    .cornerRadius(25)
            }
        }
        .padding(.horizontal, 40)
    }
    
    // MARK: - Computed Properties
    private var filteredActivities: [ActivityItem] {
        let filtered = viewModel.activities.filter { activity in
            // Filter by type
            switch selectedFilter {
            case .all:
                return true
            case .unread:
                return !activity.isRead
            case .likes:
                return activity.type == .like
            case .comments:
                return activity.type == .comment
            case .follows:
                return activity.type == .follow
            case .mentions:
                return activity.type == .mention
            }
        }
        
        // Filter by search text
        if searchText.isEmpty {
            return filtered
        } else {
            return filtered.filter { activity in
                activity.user.username.localizedCaseInsensitiveContains(searchText) ||
                (activity.content?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    private var todayActivitiesCount: Int {
        let today = Calendar.current.startOfDay(for: Date())
        return viewModel.activities.filter { activity in
            Calendar.current.isDate(activity.timestamp, inSameDayAs: today)
        }.count
    }
    
    // MARK: - Helper Methods
    private func refreshActivities() async {
        isRefreshing = true
        await viewModel.loadActivities()
        isRefreshing = false
    }
    
    private func handleActivityAction(_ activity: ActivityItem, _ action: ActivityAction) {
        switch action {
        case .accept:
            // Handle friend request accept
            hapticFeedback.impactOccurred()
        case .decline:
            // Handle friend request decline
            hapticFeedback.impactOccurred()
        case .follow:
            // Handle follow user
            hapticFeedback.impactOccurred()
        case .viewPost:
            // Handle view post
            hapticFeedback.impactOccurred()
        }
    }
}

// MARK: - Supporting Views
struct ModernActivityCard: View {
    let activity: ActivityItem
    let onTap: () -> Void
    let onMarkAsRead: () -> Void
    let onAction: (ActivityAction) -> Void
    
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var isPressed = false
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Profile image with status indicator
                ZStack {
                    AsyncImage(url: URL(string: activity.user.profileImage)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Image(activity.user.profileImage)
                            .resizable()
                            .scaledToFill()
                    }
                    .frame(width: 56, height: 56)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(activity.isRead ? Color.clear : themeManager.primary, lineWidth: 2)
                    )
                    
                    // Verified badge
                    if activity.user.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.blue)
                            .background(Circle().fill(Color.white))
                            .offset(x: 20, y: 20)
                    }
                    
                    // Activity type icon
                    ZStack {
                        Circle()
                            .fill(activity.type.color)
                            .frame(width: 24, height: 24)
                        
                        Image(systemName: activity.type.icon)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .offset(x: -20, y: -20)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 6) {
                    // Main text
                    Text(activity.activityText)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(themeManager.text)
                        .lineLimit(2)
                    
                    // Content preview
                    if let content = activity.content {
                        Text(content)
                            .font(.system(size: 14))
                            .foregroundColor(themeManager.secondaryText)
                            .lineLimit(2)
                    }
                    
                    // Timestamp
                    Text(activity.timeAgo)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(themeManager.secondaryText)
                }
                
                Spacer()
                
                // Right side content
                rightSideContent
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(themeManager.cardBackground)
                    .shadow(color: themeManager.shadow, radius: activity.isRead ? 2 : 6, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(activity.isRead ? Color.clear : themeManager.primary.opacity(0.3), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0.1) {
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
            }
        }
        .contextMenu {
            Button(action: onMarkAsRead) {
                Label(activity.isRead ? "Mark as Unread" : "Mark as Read", 
                      systemImage: activity.isRead ? "envelope.badge" : "envelope.open")
            }
            
            Button(action: { onAction(.viewPost) }) {
                Label("View Post", systemImage: "eye")
            }
            
            Button(action: { }) {
                Label("Hide", systemImage: "eye.slash")
            }
        }
    }
    
    @ViewBuilder
    private var rightSideContent: some View {
        VStack(spacing: 8) {
            // Post image or action buttons
            if let postImage = activity.postImage {
                Image(postImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.white, lineWidth: 2)
                    )
            } else if activity.type == .friendRequest {
                VStack(spacing: 6) {
                    Button(action: { onAction(.accept) }) {
                        Text("Accept")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue)
                            .cornerRadius(15)
                    }
                    
                    Button(action: { onAction(.decline) }) {
                        Text("Decline")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(15)
                    }
                }
            } else if activity.type == .follow {
                Button(action: { onAction(.follow) }) {
                    Text("Follow")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(themeManager.primary)
                        .cornerRadius(15)
                }
            }
            
            // Unread indicator
            if !activity.isRead {
                Circle()
                    .fill(themeManager.primary)
                    .frame(width: 8, height: 8)
            }
        }
    }
}

// MARK: - Supporting Types
enum ActivityFilter: String, CaseIterable {
    case all = "All"
    case unread = "Unread"
    case likes = "Likes"
    case comments = "Comments"
    case follows = "Follows"
    case mentions = "Mentions"
    
    var title: String { rawValue }
    
    var icon: String {
        switch self {
        case .all: return "bell"
        case .unread: return "bell.badge"
        case .likes: return "heart"
        case .comments: return "bubble.left"
        case .follows: return "person.2"
        case .mentions: return "at"
        }
    }
}

enum ActivityAction {
    case accept
    case decline
    case follow
    case viewPost
}

// MARK: - Activity Settings View
struct ActivitySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Activity Settings")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(themeManager.text)
                    .padding(.top, 20)
                
                // Settings options here
                VStack(spacing: 16) {
                    SettingRow(title: "Push Notifications", icon: "bell", isEnabled: .constant(true))
                    SettingRow(title: "Email Notifications", icon: "envelope", isEnabled: .constant(false))
                    SettingRow(title: "Activity Sounds", icon: "speaker.wave.2", isEnabled: .constant(true))
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .background(themeManager.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct SettingRow: View {
    let title: String
    let icon: String
    @Binding var isEnabled: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.blue)
                .frame(width: 24)
            
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.primary)
            
            Spacer()
            
            Toggle("", isOn: $isEnabled)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Activity Detail View
struct ActivityDetailView: View {
    let activity: ActivityItem
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Activity Detail")
                    .font(.title)
                    .padding()
                
                Text(activity.activityText)
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Extensions
extension ActivityItem {
    var activityText: String {
        switch type {
        case .follow:
            return "\(user.username) started following you"
        case .like:
            return "\(user.username) liked your post"
        case .comment:
            return "\(user.username) commented on your post"
        case .mention:
            return "\(user.username) mentioned you in a post"
        case .friendRequest:
            return "\(user.username) sent you a friend request"
        case .postShare:
            return "\(user.username) shared your post"
        }
    }
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

extension ActivityItem.ActivityType {
    var icon: String {
        switch self {
        case .follow: return "person.badge.plus"
        case .like: return "heart.fill"
        case .comment: return "bubble.left.fill"
        case .mention: return "at"
        case .friendRequest: return "person.2.fill"
        case .postShare: return "square.and.arrow.up"
        }
    }
    
    var color: Color {
        switch self {
        case .follow: return .blue
        case .like: return .red
        case .comment: return .green
        case .mention: return .purple
        case .friendRequest: return .orange
        case .postShare: return .teal
        }
    }
}

// MARK: - Preview
#if DEBUG
struct ActivityView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ActivityView()
                .environmentObject(ThemeManager.shared)
                .previewDisplayName("Light Mode")
            
            ActivityView()
                .environmentObject(ThemeManager.shared)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
#endif