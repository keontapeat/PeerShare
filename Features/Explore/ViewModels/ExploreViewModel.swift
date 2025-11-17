import Foundation
import SwiftUI

class ExploreViewModel: ObservableObject {
    @Published var stories: [Story] = []
    @Published var filteredPosts: [Post] = []
    @Published var isLoading: Bool = false

    init() {
        loadMockData()
    }

    func loadMockData() {
        // Correct property for mock stories
        self.stories = Story.sampleStories

        // Generate realistic mock data for posts
        let authorNames = ["Emma Smith", "Alex Photo", "Travel Junkie", "Art Creative", "Nature Lover"]
        let titles = [
            "Beautiful Sunset",
            "Urban Photography",
            "Nature's Beauty",
            "City Life",
            "Adventure Time"
        ]
        let captions = [
            "Amazing sunset at the beach! 🌅",
            "Coffee and creativity ☕️",
            "Adventure awaits around every corner 🌎",
            "Urban exploration finds 🏙",
            "Nature's beauty never fails to amaze me 🌿"
        ]
        let contents = [
            "Captured this magical moment during golden hour...",
            "Exploring the hidden gems of our city...",
            "Sometimes you need to take a step back...",
            "The urban jungle has its own kind of beauty...",
            "Every adventure teaches us something new..."
        ]
        let imageBaseURL = "https://picsum.photos/"
        let imageSizes = [400, 500, 600, 700]

        self.filteredPosts = (0..<20).map { index in
            let authorName = authorNames[index % authorNames.count]
            let title = titles[index % titles.count]
            let caption = captions[index % captions.count]
            let content = contents[index % contents.count]
            let size = imageSizes[index % imageSizes.count]
            let timeInterval = TimeInterval(index * 3600)

            return Post(
                id: UUID(),
                imageURL: "\(imageBaseURL)\(size)",
                authorName: authorName,
                likes: Int.random(in: 50...1000),
                title: title,
                caption: caption,
                content: content,
                timestamp: Date().addingTimeInterval(-timeInterval),
                isLiked: Bool.random(),
                comments: Int.random(in: 5...50)
            )
        }
    }

    func fetchContent(for tab: Int) async {
        self.isLoading = true
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        self.filteredPosts.shuffle()
        self.isLoading = false
    }
}

// MARK: - Preview Provider
#if DEBUG
struct ExploreViewModel_Previews: PreviewProvider {
    static var previews: some View {
        Text("ExploreViewModel Preview")
            .environmentObject(ExploreViewModel())
    }
}
#endif

// End of file. No additional code.\
