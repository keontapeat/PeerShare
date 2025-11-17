import SwiftUI
import UIKit

@MainActor
class FeedViewModel: ObservableObject {
    @Published var posts: [FeedPost] = []
    @Published var isLoading = false
    @Published var error: String?
    
    func fetchPosts() async {
        isLoading = true
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        posts = [
            FeedPost(id: "1",
                    authorName: "John Doe",
                    authorImageName: "profile_pic",
                    content: "Exploring new features in SwiftUI!",
                    timestamp: Date(),
                    likes: 42,
                    comments: 7,
                    isLiked: false),
            FeedPost(id: "2",
                    authorName: "Jane Smith",
                    authorImageName: "profile_pic2",
                    content: "Working on an exciting project",
                    timestamp: Date().addingTimeInterval(-3600),
                    likes: 24,
                    comments: 3,
                    isLiked: true)
        ]
        isLoading = false
    }
    
    func likePost(_ post: FeedPost) {
        if let index = posts.firstIndex(where: { $0.id == post.id }) {
            posts[index].isLiked.toggle()
            posts[index].likes += posts[index].isLiked ? 1 : -1
        }
    }
    
    func sharePost(_ post: FeedPost) {
        let content = "\(post.authorName) shared: \(post.content)"
        let activityVC = UIActivityViewController(activityItems: [content], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(FeedViewModel())
}

// End of file. No additional code.
