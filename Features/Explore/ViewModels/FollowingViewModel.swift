import SwiftUI

class FollowingViewModel: ObservableObject {
    @Published var followingPosts: [Post] = []
    @Published var isLoading = false
    
    func fetchFollowingPosts() async {
        isLoading = true
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Mock data
        followingPosts = [
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/500",
                 authorName: "John Smith",
                 likes: 42,
                 title: "Morning Adventure",
                 caption: "Starting the day right! ☀️",
                 content: "Went for an early morning hike and caught this amazing sunrise.",
                 timestamp: Date(),
                 isLiked: false,
                 comments: 15),
            
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/501",
                 authorName: "Emma Wilson",
                 likes: 67,
                 title: "City Lights",
                 caption: "Urban photography at its finest 🌃",
                 content: "Exploring the city after dark reveals a whole new world of possibilities.",
                 timestamp: Date().addingTimeInterval(-3600),
                 isLiked: true,
                 comments: 28),
            
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/502",
                 authorName: "Michael Brown",
                 likes: 89,
                 title: "Coffee Break",
                 caption: "Perfect afternoon pick-me-up ☕",
                 content: "Found this cozy little café tucked away in a quiet corner.",
                 timestamp: Date().addingTimeInterval(-7200),
                 isLiked: false,
                 comments: 32),
            
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/503",
                 authorName: "Sarah Davis",
                 likes: 123,
                 title: "Nature's Canvas",
                 caption: "Mother nature showing off 🌸",
                 content: "Sometimes you need to stop and appreciate the little things in life.",
                 timestamp: Date().addingTimeInterval(-10800),
                 isLiked: true,
                 comments: 45),
            
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/504",
                 authorName: "Alex Turner",
                 likes: 234,
                 title: "Weekend Vibes",
                 caption: "Living my best life 🎉",
                 content: "Making memories with the best people I know.",
                 timestamp: Date().addingTimeInterval(-14400),
                 isLiked: false,
                 comments: 67)
        ]
        
        isLoading = false
    }
}

// MARK: - Preview Provider
#if DEBUG
struct FollowingViewModel_Previews: PreviewProvider {
    static var previews: some View {
        Text("FollowingViewModel Preview")
            .environmentObject(FollowingViewModel())
    }
}
#endif

// End of file. No additional code.
