import SwiftUI

struct DetailView: View {
    // Properties remain the same
    let post: Post
    let namespace: Namespace.ID
    let onDismiss: () -> Void
    
    @State private var showFullContent = false
    @State private var isImageLoaded = false
    @GestureState private var dragOffset = CGSize.zero
    
    var body: some View {
        ZStack {
            // Background color remains the same
            Color.black
                .ignoresSafeArea()
                .opacity(showFullContent ? 0.9 : 0)
                .animation(.easeInOut, value: showFullContent)
            
            VStack(spacing: 0) {
                // Header remains the same
                HStack {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                            .font(.system(size: 20, weight: .semibold))
                            .padding()
                    }
                    Spacer()
                }
                .opacity(showFullContent ? 1 : 0)
                .animation(.easeIn.delay(0.3), value: showFullContent)
                
                // Content section remains the same
                AsyncImage(url: URL(string: post.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.opacity(0.3)
                            .overlay(ProgressView())
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .matchedGeometryEffect(id: post.id, in: namespace)
                            .onAppear { isImageLoaded = true }
                    case .failure:
                        Color.gray.opacity(0.3)
                            .overlay(Image(systemName: "photo"))
                    @unknown default:
                        Color.gray.opacity(0.3)
                    }
                }
                
                // Footer section updated to use authorName instead of username
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(post.authorName)
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                        Text(post.timestamp, style: .relative)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Text(post.caption)
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .lineLimit(3)
                    
                    HStack(spacing: 24) {
                        Button(action: {}) {
                            HStack {
                                Image(systemName: post.isLiked ? "heart.fill" : "heart")
                                    .foregroundColor(post.isLiked ? .red : .white)
                                Text("\(post.likes)")
                            }
                        }
                        
                        Button(action: {}) {
                            HStack {
                                Image(systemName: "message")
                                Text("\(post.comments)")
                            }
                        }
                        
                        Button(action: {}) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                    .foregroundColor(.white)
                }
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [.clear, .black.opacity(0.5)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .opacity(showFullContent ? 1 : 0)
                .animation(.easeIn.delay(0.2), value: showFullContent)
            }
            .offset(y: dragOffset.height)
            .gesture(
                DragGesture()
                    .updating($dragOffset) { value, state, _ in
                        state = value.translation
                    }
                    .onEnded { value in
                        if abs(value.translation.height) > 100 {
                            withAnimation(.spring()) {
                                onDismiss()
                            }
                        }
                    }
            )
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                showFullContent = true
            }
        }
    }
}

// MARK: - Preview Provider
#if DEBUG
struct DetailView_Previews: PreviewProvider {
    @Namespace static var namespace
    
    static var previews: some View {
        DetailView(
            post: Post.mockPost, // Updated to use mockPost instead of preview
            namespace: namespace,
            onDismiss: {}
        )
    }
}
#endif

// End of file. No additional code.
