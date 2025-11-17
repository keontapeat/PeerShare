import Foundation
import SwiftUI

@MainActor
class ActivityViewModel: ObservableObject {
    @Published var activities: [ActivityItem] = []
    @Published var isLoading = false
    @Published var unreadCount = 0
    
    init() {
        loadMockData()
    }
    
    func loadActivities() async {
        isLoading = true
        // Simulate API call
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        loadMockData()
        isLoading = false
    }
    
    func markAsRead(_ activity: ActivityItem) {
        if let index = activities.firstIndex(where: { $0.id == activity.id }) {
            let updatedActivity = ActivityItem(
                type: activity.type,
                user: activity.user,
                timestamp: activity.timestamp,
                content: activity.content,
                postImage: activity.postImage,
                isRead: true
            )
            activities[index] = updatedActivity
            updateUnreadCount()
        }
    }
    
    func markAllAsRead() {
        activities = activities.map { activity in
            ActivityItem(
                type: activity.type,
                user: activity.user,
                timestamp: activity.timestamp,
                content: activity.content,
                postImage: activity.postImage,
                isRead: true
            )
        }
        unreadCount = 0
    }
    
    private func updateUnreadCount() {
        unreadCount = activities.filter { !$0.isRead }.count
    }
    
    private func loadMockData() {
        activities = [
            ActivityItem(
                type: .follow,
                user: ActivityUser(username: "sarah_creator", profileImage: "friend_profile", isVerified: true),
                timestamp: Date().addingTimeInterval(-3600),
                content: nil,
                postImage: nil,
                isRead: false
            ),
            ActivityItem(
                type: .like,
                user: ActivityUser(username: "mike_photo", profileImage: "friend_profile2", isVerified: false),
                timestamp: Date().addingTimeInterval(-7200),
                content: nil,
                postImage: "friend_post",
                isRead: false
            ),
            ActivityItem(
                type: .comment,
                user: ActivityUser(username: "alex_dev", profileImage: "friend_profile3", isVerified: true),
                timestamp: Date().addingTimeInterval(-10800),
                content: "Amazing shot! 🔥",
                postImage: "friend_post2",
                isRead: true
            ),
            ActivityItem(
                type: .mention,
                user: ActivityUser(username: "creative_studio", profileImage: "friend_profile4", isVerified: true),
                timestamp: Date().addingTimeInterval(-14400),
                content: "Check out this incredible work by @keontapeat",
                postImage: "friend_post3",
                isRead: false
            ),
            ActivityItem(
                type: .friendRequest,
                user: ActivityUser(username: "new_photographer", profileImage: "friend_profile5", isVerified: false),
                timestamp: Date().addingTimeInterval(-18000),
                content: nil,
                postImage: nil,
                isRead: false
            )
        ]
        updateUnreadCount()
    }
}