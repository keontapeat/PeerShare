import SwiftUI

// MARK: - Post Comment Model
struct PostComment: Identifiable {
    let id: String
    let userId: String
    let content: String
    let timestamp: Date
    
    init(id: String = UUID().uuidString,
         userId: String,
         content: String,
         timestamp: Date = Date()) {
        self.id = id
        self.userId = userId
        self.content = content
        self.timestamp = timestamp
    }
}

// MARK: - Comments View
struct CommentsView: View {
    // Properties remain the same
    let feedPost: FeedPost
    @StateObject private var viewModel = CommentsViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var newComment = ""
    
    // Body remains the same until fetchComments function
    var body: some View {
        NavigationView {
            VStack {
                if !viewModel.comments.isEmpty {
                    List(viewModel.comments) { comment in
                        CommentRowView(comment: comment)
                    }
                    .listStyle(PlainListStyle())
                } else {
                    ContentUnavailableView("No Comments",
                                         systemImage: "bubble.left",
                                         description: Text("Be the first to comment"))
                }
                
                // Comment input field
                HStack {
                    TextField("Add a comment...", text: $newComment)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                    
                    Button {
                        Task {
                            await submitComment()
                        }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(.blue)
                            .font(.title2)
                    }
                    .disabled(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .padding(.trailing)
                }
                .padding(.vertical, 8)
                .background(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 5, y: -2)
            }
            .navigationTitle("Comments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.fetchComments(for: feedPost)
            }
        }
    }
    
    // Submit comment function remains the same
    private func submitComment() async {
        guard !newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        await viewModel.addComment(newComment, to: feedPost)
        newComment = ""
    }
}

// CommentRowView remains the same
struct CommentRowView: View {
    let comment: PostComment
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 40)
                VStack(alignment: .leading) {
                    Text(comment.userId)
                        .font(.headline)
                    Text(comment.timestamp, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(comment.content)
                .font(.body)
                .padding(.leading, 52)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Comments ViewModel
@MainActor
final class CommentsViewModel: ObservableObject {
    @Published private(set) var comments: [PostComment] = []
    
    func fetchComments(for post: FeedPost) async {
        // Simulate network fetch
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        comments = [
            PostComment(id: UUID().uuidString,
                       userId: "Alice Smith",
                       content: "Great post!",
                       timestamp: Date().addingTimeInterval(-3600)),
            PostComment(id: UUID().uuidString,
                       userId: "Bob Johnson",
                       content: "Thanks for sharing!",
                       timestamp: Date().addingTimeInterval(-7200))
        ]
    }
    
    func addComment(_ content: String, to post: FeedPost) async {
        let newComment = PostComment(id: UUID().uuidString,
                                    userId: "Current User",
                                    content: content,
                                    timestamp: Date())
        comments.insert(newComment, at: 0)
    }
}

// Preview remains the same
#Preview {
    CommentsView(feedPost: FeedPost.mockPosts[0])
}

// End of file
