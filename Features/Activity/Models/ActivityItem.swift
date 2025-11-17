import Foundation

struct ActivityItem: Identifiable, Hashable {
    let id = UUID()
    let type: ActivityType
    let user: ActivityUser
    let timestamp: Date
    let content: String?
    let postImage: String?
    let isRead: Bool
    
    enum ActivityType {
        case follow
        case like
        case comment
        case mention
        case friendRequest
        case postShare
    }
}

struct ActivityUser: Identifiable, Hashable {
    let id = UUID()
    let username: String
    let profileImage: String
    let isVerified: Bool
}