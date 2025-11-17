// Required imports
import SwiftUI
import AVKit

struct PostCard: View {
    let post: FeedPost
    @ObservedObject var viewModel: FeedViewModel
    @State private var showComments = false
    @State private var animateHeart = false
    
    // Add video player state
    @State private var videoPlayer: AVPlayer? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author header section remains the same
            HStack(spacing: 12) {
                ProfileImage(imageName: post.authorImageName)
                    .frame(width: 40, height: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(post.authorName)
                        .font(.headline)
                    Text(post.timestamp, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Menu {
                    Button(action: { viewModel.sharePost(post) }) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    Button(action: { reportPost() }) {
                        Label("Report", systemImage: "exclamationmark.triangle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.secondary)
                }
            }
            
            // Content section remains the same
            Text(post.content)
                .font(.body)
                .lineSpacing(4)
            
            // Media content section - updated video player
            if let imageName = post.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            if let videoURL = post.videoURL {
                VideoPlayer(player: AVPlayer(url: URL(fileURLWithPath: videoURL)))
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .onAppear {
                        // Initialize video player when view appears
                        videoPlayer = AVPlayer(url: URL(fileURLWithPath: videoURL))
                    }
                    .onDisappear {
                        // Cleanup video player when view disappears
                        videoPlayer?.pause()
                        videoPlayer = nil
                    }
            }
            
            // Rest of the view remains the same
            HStack(spacing: 20) {
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        animateHeart = true
                        Task {
                            await viewModel.likePost(post)
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        animateHeart = false
                    }
                }) {
                    Label("\(post.likes)", systemImage: post.isLiked ? "heart.fill" : "heart")
                        .foregroundColor(post.isLiked ? .red : .secondary)
                        .scaleEffect(animateHeart ? 1.2 : 1.0)
                }
                
                Button(action: { showComments.toggle() }) {
                    Label("\(post.comments)", systemImage: "bubble.left")
                        .foregroundColor(.secondary)
                }
                
                Button(action: { viewModel.sharePost(post) }) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 2)
        .sheet(isPresented: $showComments) {
            CommentsView(feedPost: post)
        }
    }
    
    private func reportPost() {
        print("Report post: \(post.id)")
    }
}

// Preview remains the same
#if DEBUG
struct PostCard_Previews: PreviewProvider {
    static var previews: some View {
        PostCard(post: FeedPost(id: "1",
                               authorName: "John Doe",
                               authorImageName: "profile_pic",
                               content: "Sample post content",
                               imageName: "post_image",
                               videoURL: nil,
                               timestamp: Date(),
                               likes: 42,
                               comments: 7,
                               isLiked: false),
                viewModel: FeedViewModel())
            .padding()
            .previewLayout(.sizeThatFits)
    }
}
#endif

// End of file. No additional code.
