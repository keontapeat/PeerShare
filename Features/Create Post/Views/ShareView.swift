import SwiftUI

struct ShareView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var shareCount: Int
    
    private let shareOptions: [(title: String, icon: String)] = [
        ("Copy Link", "link"),
        ("Message", "message"),
        ("Email", "envelope"),
        ("Twitter", "bird"),
        ("Facebook", "square.and.arrow.up"),
        ("More", "ellipsis")
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            // Share Preview
            VStack(spacing: 12) {
                Image(systemName: "photo.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                    .frame(width: 120, height: 120)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                
                Text("Share this post")
                    .font(.headline)
            }
            .padding(.vertical)
            
            // Share Options Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 20) {
                ForEach(shareOptions, id: \.title) { option in
                    Button(action: { handleShare(option.title) }) {
                        VStack(spacing: 8) {
                            Image(systemName: option.icon)
                                .font(.system(size: 24))
                                .frame(width: 50, height: 50)
                                .background(Color(.systemGray6))
                                .clipShape(Circle())
                            
                            Text(option.title)
                                .font(.caption)
                        }
                    }
                    .foregroundColor(.primary)
                }
            }
            .padding()
            
            Spacer()
        }
        .navigationTitle("Share")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
    
    private func handleShare(_ option: String) {
        // Implement share actions here
        shareCount += 1
        dismiss()
    }
}

// Preview
struct ShareView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ShareView(shareCount: .constant(0))
        }
    }
}

