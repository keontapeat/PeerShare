// Required imports remain the same
import Foundation
import Combine
import SwiftUI

// MARK: - Comment Model remains the same
public struct Comment: Identifiable {
    public let id: String
    public let userId: String
    public let content: String
    public let timestamp: Date
}

// MARK: - FeedPost Model
public final class FeedPost: Identifiable, ObservableObject {
    public let id: String
    public let authorName: String
    public let authorImageName: String
    public let content: String
    public let imageName: String?
    public let videoURL: String?
    public let timestamp: Date
    @Published public var likes: Int
    @Published public var comments: Int
    @Published public var isLiked: Bool
    @Published public var isVideoPlaying: Bool = false
    @Published public var commentsList: [Comment] = []
    @Published public var currentMediaIndex: Int = 0
    
    // New interaction methods
    public func toggleLike() {
        isLiked.toggle()
        likes += isLiked ? 1 : -1
    }
    
    public func addComment(_ comment: Comment) {
        commentsList.append(comment)
        comments += 1
    }
    
    // Init remains the same
    public init(id: String,
         authorName: String,
         authorImageName: String,
         content: String,
         imageName: String? = nil,
         videoURL: String? = nil,
         timestamp: Date,
         likes: Int,
         comments: Int,
         isLiked: Bool = false) {
        self.id = id
        self.authorName = authorName
        self.authorImageName = authorImageName
        self.content = content
        self.imageName = imageName
        self.videoURL = videoURL
        self.timestamp = timestamp
        self.likes = likes
        self.comments = comments
        self.isLiked = isLiked
    }
    
    // Mock data remains the same
    public static var mockPosts: [FeedPost] = [
        FeedPost(id: "1",
                authorName: "scatzripky6",
                authorImageName: "friend_profile",
                content: "👨🏿30 on my neck 🧊 #NewMusicFriday #moneyisnoteverything",
                imageName: "friend_post",
                videoURL: "/Users/keonta/Downloads/AQMSO7ddQYBEV5WouUOEFhzK1hgi2D6GgmtM1hlVKnrU9qIUYiKAslApye8ZowlNDQXfURVMm-mATKcROEPUvrAIHzuXl1c6OMtb3Kk.mp4",
                timestamp: Date().addingTimeInterval(-1800),
                likes: 156,
                comments: 23),
        
        FeedPost(id: "2",
                authorName: "michael-blackson-2",
                authorImageName: "michael-blackson-2",
                content: "Who selling it?🥴",
                timestamp: Date().addingTimeInterval(-7600),
                likes: 12,
                comments: 4),
        
        FeedPost(id: "3",
                authorName: "bopfrm2800",
                authorImageName: "friend_profile2",
                content: "Happy Valentines Day From Me & Mines🥹🥰 #FreeMari",
                imageName: "friend_post2",
                timestamp: Date().addingTimeInterval(-1800),
                likes: 71,
                comments: 6),
        
        FeedPost(id: "4",
                authorName: "head_finder",
                authorImageName: "friend_profile4",
                content: "I really hate fat bitches🙄 #dontneedthat",
                imageName: "TLC-My-600-Lb-Life",
                timestamp: Date().addingTimeInterval(-2400),
                likes: 23,
                comments: 15),
        
        FeedPost(id: "5",
                authorName: "kleanupman__",
                authorImageName: "friend_profile3",
                content: "Think I'm lying wrap my sh!t wit a blindfold🥷🅱",
                imageName: "friend_post3",
                timestamp: Date().addingTimeInterval(-35 * 604_800),
                likes: 440,
                comments: 30),
        
        FeedPost(id: "6",
                authorName: "official.wayp",
                authorImageName: "friend_profile5",
                content: "RAGS 2 RICHES OUT NOW (LINK IN BIO)",
                videoURL: "/Users/keonta/Downloads/AQO31ODAtSlKoDMv8pQDtw8T4d7Mgveo4h9qI-buQj4rGhHMMqxl0VYtzEfOXOnPRCsYaEoFN22Rgs6cHooXpCslfo2cIjHZazIssfQ.mp4",
                timestamp: Date().addingTimeInterval(-35 * 604_800),
                likes: 440,
                comments: 30)
    ]
}

// End of file. No additional code.
