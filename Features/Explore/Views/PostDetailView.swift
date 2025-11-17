import SwiftUI

struct PostDetailView: View {
    let post: Post
    @State private var isImageLoaded = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                HStack {
                    Text(post.authorName)
                        .font(.headline)
                    Spacer()
                    Text(post.timestamp, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // Image
                AsyncImage(url: URL(string: post.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 300)
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .opacity(isImageLoaded ? 1 : 0)
                            .onAppear {
                                withAnimation(.easeIn(duration: 0.3)) {
                                    isImageLoaded = true
                                }
                            }
                    case .failure:
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .frame(height: 300)
                    @unknown default:
                        EmptyView()
                    }
                }
                
                // Interaction buttons
                HStack(spacing: 20) {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: post.isLiked ? "heart.fill" : "heart")
                                .foregroundColor(post.isLiked ? .red : .primary)
                            Text("\(post.likes)")
                        }
                    }
                    
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "message")
                            Text("\(post.comments)")
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                .padding(.horizontal)
                
                // Content
                VStack(alignment: .leading, spacing: 12) {
                    Text(post.title)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(post.caption)
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    Text(post.content)
                        .font(.body)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.vertical)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview Provider
#if DEBUG
struct PostDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            PostDetailView(post: Post.mockPost)
        }
    }
}
#endif

// End of file. No additional code.
