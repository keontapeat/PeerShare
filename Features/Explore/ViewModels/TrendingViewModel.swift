import SwiftUI

class TrendingViewModel: ObservableObject {
    @Published var trendingPosts: [Post] = []
    @Published var isLoading = false
    
    func fetchTrendingPosts() async {
        isLoading = true
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Mock trending data with high engagement numbers
        trendingPosts = [
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/800",
                 authorName: "TrendSetter",
                 likes: 5423,
                 title: "Viral Moment",
                 caption: "When nature meets art 🎨",
                 content: "This unexpected moment became the highlight of my week.",
                 timestamp: Date(),
                 isLiked: true,
                 comments: 342),
            
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/801",
                 authorName: "ViralCreator",
                 likes: 8756,
                 title: "Epic Discovery",
                 caption: "You won't believe what I found! 😱",
                 content: "Sometimes the best discoveries happen by accident.",
                 timestamp: Date().addingTimeInterval(-7200),
                 isLiked: false,
                 comments: 567),
            
            Post(id: UUID(),
                 imageURL: "https://picsum.photos/802",
                 authorName: "TopInfluencer",
                 likes: 12543,
                 title: "Breaking Trends",
                 caption: "Leading the way 🚀",
                 content: "Setting new trends and breaking records.",
                 timestamp: Date().addingTimeInterval(-14400),
                 isLiked: true,
                 comments: 891)
        ]
        
        isLoading = false
    }
}

// MARK: - Preview Provider
#if DEBUG
struct TrendingViewModel_Previews: PreviewProvider {
    static var previews: some View {
        Text("TrendingViewModel Preview")
            .environmentObject(TrendingViewModel())
    }
}
#endif

// End of file. No additional code.
