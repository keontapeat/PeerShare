// Required imports
import Foundation

// MARK: - Mock Data Extension
extension FeedPost {
    // Mock data generator
    public static var mymockPosts: [FeedPost] = [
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
