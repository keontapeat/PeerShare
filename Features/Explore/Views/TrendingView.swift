import SwiftUI

struct TrendingView: View {
    let columns = [
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1),
        GridItem(.flexible(), spacing: 1)
    ]
    
    @StateObject private var viewModel = TrendingViewModel()
    @Namespace private var namespace
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 1) {
                ForEach(viewModel.trendingPosts) { post in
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
            await viewModel.fetchTrendingPosts()
        }
        .task {
            await viewModel.fetchTrendingPosts()
        }
    }
}

struct TrendingView_Previews: PreviewProvider {
    static var previews: some View {
        TrendingView()
    }
}

// End of file. No additional code.
