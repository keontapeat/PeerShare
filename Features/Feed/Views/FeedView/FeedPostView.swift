// Required imports
import SwiftUI
import AVKit

// MARK: - FeedPostView
public struct FeedPostView: View {
    @ObservedObject var post: FeedPost
    @State private var showingLikeAnimation = false
    @State private var animationScale: CGFloat = 1
    @State private var showingCommentSheet = false
    @State private var showingShareSheet = false
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Author header with modern styling
            HStack(spacing: 12) {
                Image(post.authorImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.gray.opacity(0.2), lineWidth: 1))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.authorName)
                        .font(.system(size: 15, weight: .semibold))
                    Text(post.timestamp, style: .relative)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Menu {
                    Button(action: { showingShareSheet = true }) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    Button(action: {}) {
                        Label("Report", systemImage: "exclamationmark.triangle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.primary)
                        .padding(8)
                        .contentShape(Circle())
                }
            }
            .padding(.horizontal, 16)
            
            // Content section
            if !post.content.isEmpty {
                Text(post.content)
                    .font(.system(size: 15))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 4)
            }
            
            if post.imageName == nil && post.videoURL == nil {
                // Status post styling
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 8)
            } else {
                // Media content
                TabView {
                    if let imageName = post.imageName {
                        Image(imageName)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(maxWidth: .infinity)
                            .clipped()
                    }
                    if let videoURL = post.videoURL {
                        VideoPlayer(player: AVPlayer(url: URL(fileURLWithPath: videoURL)))
                            .aspectRatio(16/9, contentMode: .fill)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            .onDisappear {
                                post.isVideoPlaying = false
                            }
                    }
                }
                .frame(height: UIScreen.main.bounds.width)
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            
            // Action buttons with animations
            HStack(spacing: 20) {
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        post.toggleLike()
                        showingLikeAnimation = true
                        animationScale = 1.5
                    }
                }) {
                    Image(systemName: post.isLiked ? "heart.fill" : "heart")
                        .foregroundColor(post.isLiked ? .red : .primary)
                        .font(.system(size: 22))
                        .scaleEffect(animationScale)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: animationScale)
                }
                .onChange(of: showingLikeAnimation) { newValue in
                    if newValue {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            animationScale = 1.0
                            showingLikeAnimation = false
                        }
                    }
                }
                
                Button(action: { showingCommentSheet = true }) {
                    Image(systemName: "bubble.left")
                        .font(.system(size: 20))
                }
                
                Button(action: { showingShareSheet = true }) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 20))
                }
                
                Spacer()
                
                Text("\(post.likes) likes • \(post.comments) comments")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
        .sheet(isPresented: $showingCommentSheet) {
            NavigationView {
                List(post.commentsList) { comment in
                    VStack(alignment: .leading) {
                        Text(comment.content)
                            .font(.system(size: 14))
                        Text(comment.timestamp, style: .relative)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .navigationTitle("Comments")
                .navigationBarItems(trailing: Button("Done") {
                    showingCommentSheet = false
                })
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let url = URL(string: "https://yourapp.com/posts/\(post.id)") {
                ShareSheet(activityItems: [url])
            }
        }
    }
}

// MARK: - ShareSheet
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview Provider
#if DEBUG
struct FeedPostView_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(FeedPost.mockPosts) { post in
                    FeedPostView(post: post)
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
    }
}
#endif

// End of file. No additional code.
