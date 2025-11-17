import SwiftUI

struct FollowingView: View {
    let columns = [
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1)
    ]
    
    @StateObject private var viewModel = FollowingViewModel()
    @Namespace private var namespace
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 1) {
                ForEach(viewModel.followingPosts) { post in
                    NavigationLink(destination: PostDetailView(post: post)) {
                        PostThumbnail(post: post)
                            .aspectRatio(1, contentMode: .fill)
                            .matchedGeometryEffect(id: post.id, in: namespace)
                            .shadow(radius: 2)
                    }
                }
            }
        }
        .refreshable {
            await viewModel.fetchFollowingPosts()
        }
        .task {
            await viewModel.fetchFollowingPosts()
        }
    }
}

struct FollowingView_Previews: PreviewProvider {
    static var previews: some View {
        FollowingView()
    }
}

// End of file. No additional code.
