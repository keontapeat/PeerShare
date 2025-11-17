import Foundation

struct User: Identifiable, Codable {
    let id: String
    let name: String
    let profilePictureURL: URL?
    let username: String  // Add this property
    let status: String    // Add this property
    let displayName: String?
    let profileImage: String?
    let isOnline: Bool?
    let isVerified: Bool?

    var effectiveDisplayName: String {
        displayName ?? name
    }

    var effectiveProfileImage: String {
        profileImage ?? "user-profile-image"
    }

    var effectiveIsOnline: Bool {
        isOnline ?? false
    }

    var effectiveIsVerified: Bool {
        isVerified ?? false
    }

    init(id: String, name: String, profilePictureURL: URL? = nil, username: String, status: String, displayName: String? = nil, profileImage: String? = nil, isOnline: Bool? = nil, isVerified: Bool? = nil) {
        self.id = id
        self.name = name
        self.profilePictureURL = profilePictureURL
        self.username = username
        self.status = status
        self.displayName = displayName
        self.profileImage = profileImage
        self.isOnline = isOnline
        self.isVerified = isVerified
    }

    init(id: String, username: String, displayName: String, profileImage: String, isOnline: Bool, isVerified: Bool) {
        self.id = id
        self.name = displayName
        self.profilePictureURL = nil
        self.username = username
        self.status = "Available"
        self.displayName = displayName
        self.profileImage = profileImage
        self.isOnline = isOnline
        self.isVerified = isVerified
    }
}

extension User {
    static var mock: User {
        return User(
            id: "1",
            name: "Mock User",
            profilePictureURL: nil,
            username: "mockuser",
            status: "Excited to use this app!",
            displayName: "Mock User",
            profileImage: "user-profile-image",
            isOnline: true,
            isVerified: false
        )
    }

    static var mockMessagingUsers: [User] {
        [
            User(id: "1", username: "sarah_creator", displayName: "Sarah Creator", profileImage: "friend_profile", isOnline: true, isVerified: true),
            User(id: "2", username: "mike_photo", displayName: "Mike Photo", profileImage: "friend_profile2", isOnline: false, isVerified: false),
            User(id: "3", username: "alex_dev", displayName: "Alex Developer", profileImage: "friend_profile3", isOnline: true, isVerified: true)
        ]
    }
}