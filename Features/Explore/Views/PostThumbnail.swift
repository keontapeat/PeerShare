import SwiftUI

struct PostThumbnail: View {
    let post: Post
    @State private var isLoaded = false
    
    var body: some View {
        AsyncImage(url: URL(string: post.imageURL)) { phase in
            switch phase {
            case .empty:
                Color.gray.opacity(0.3)
                    .overlay {
                        ProgressView()
                    }
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .opacity(isLoaded ? 1 : 0)
                    .onAppear {
                        withAnimation(.easeIn(duration: 0.3)) {
                            isLoaded = true
                        }
                    }
            case .failure(_):
                Color.gray.opacity(0.3)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    }
            @unknown default:
                Color.gray.opacity(0.3)
            }
        }
        .clipped()
    }
}

// MARK: - Preview Provider
#if DEBUG
struct PostThumbnail_Previews: PreviewProvider {
    static var previews: some View {
        PostThumbnail(post: Post.mockPost) // Updated to use mockPost
            .frame(width: 200, height: 200)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
#endif

// End of file. No additional code.
