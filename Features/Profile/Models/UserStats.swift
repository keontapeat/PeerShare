import Foundation

struct UserStats: Codable {
    let followersCount: Int
    let followingCount: Int
    
    enum CodingKeys: String, CodingKey {
        case followersCount = "followers_count"
        case followingCount = "following_count"
    }
}

// End of file. No additional code.
