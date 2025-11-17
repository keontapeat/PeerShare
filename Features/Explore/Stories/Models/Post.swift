import Foundation

struct Post: Codable, Identifiable {
    let id: UUID
    let imageURL: String
    let authorName: String
    let likes: Int
    let title: String
    let caption: String
    let content: String
    let timestamp: Date
    var isLiked: Bool
    let comments: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case imageURL = "image_url"
        case authorName = "author_name"
        case likes
        case title
        case caption
        case content
        case timestamp
        case isLiked = "is_liked"
        case comments
    }
}

// MARK: - Preview Helper
extension Post {
    static var mockPost: Post {
        Post(
            id: UUID(),
            imageURL: "https://picsum.photos/400",
            authorName: "Emma Smith",
            likes: 100,
            title: "Beautiful Sunset",
            caption: "Amazing sunset at the beach! 🌅",
            content: "Captured this magical moment during golden hour...",
            timestamp: Date(),
            isLiked: false,
            comments: 10
        )
    }
}

// End of file. No additional code.
