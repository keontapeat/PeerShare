import SwiftUI

struct StickerPickerView: View {
    let onStickerSelected: (StoryEditor.StickerItem.StickerType) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: StickerCategory = .emoji
    @State private var searchText = ""
    
    enum StickerCategory: String, CaseIterable {
        case emoji = "Emoji"
        case location = "Location"
        case mention = "Mention"
        case hashtag = "Hashtag"
        case gif = "GIF"
        case poll = "Poll"
        case question = "Question"
        
        var icon: String {
            switch self {
            case .emoji: return "face.smiling"
            case .location: return "location.fill"
            case .mention: return "at"
            case .hashtag: return "number"
            case .gif: return "play.rectangle"
            case .poll: return "chart.bar"
            case .question: return "questionmark.circle"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Search stickers...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Category Tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(StickerCategory.allCases, id: \.self) { category in
                            Button(action: {
                                selectedCategory = category
                            }) {
                                VStack(spacing: 6) {
                                    Image(systemName: category.icon)
                                        .font(.system(size: 20, weight: .medium))
                                        .foregroundColor(selectedCategory == category ? .blue : .gray)
                                    
                                    Text(category.rawValue)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(selectedCategory == category ? .blue : .gray)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedCategory == category ? Color.blue.opacity(0.1) : Color.clear)
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                
                // Content
                ScrollView {
                    LazyVStack(spacing: 20) {
                        contentForSelectedCategory()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Add Sticker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func contentForSelectedCategory() -> some View {
        switch selectedCategory {
        case .emoji:
            emojiGrid()
        case .location:
            locationOptions()
        case .mention:
            mentionOptions()
        case .hashtag:
            hashtagOptions()
        case .gif:
            gifOptions()
        case .poll:
            pollOptions()
        case .question:
            questionOptions()
        }
    }
    
    // MARK: - Emoji Grid
    @ViewBuilder
    private func emojiGrid() -> some View {
        let emojis = ["😀", "😂", "🥰", "😎", "🤔", "😴", "🥳", "😍", "🤗", "😊", "😜", "😇", "🙃", "😋", "🤪", "😘", "😗", "😙", "😚", "🥲", "😉", "😌", "😔", "😑", "😐", "😶", "😏", "😒", "🙄", "😬", "🤐", "😮", "🤯", "😳", "🥺", "😢", "😭", "😤", "😠", "😡", "🤬", "😈", "👿", "💀", "☠️", "🤡", "👹", "👺", "👻", "👽", "🤖", "💩", "😺", "😸", "😹", "😻", "😼", "😽", "🙀", "😿", "😾"]
        
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 16) {
            ForEach(emojis, id: \.self) { emoji in
                Button(action: {
                    onStickerSelected(.emoji(emoji))
                    dismiss()
                }) {
                    Text(emoji)
                        .font(.system(size: 32))
                        .frame(width: 50, height: 50)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Location Options
    @ViewBuilder
    private func locationOptions() -> some View {
        VStack(spacing: 16) {
            ForEach(["New York, NY", "Los Angeles, CA", "Chicago, IL", "Houston, TX", "Phoenix, AZ"], id: \.self) { location in
                Button(action: {
                    onStickerSelected(.location(location))
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.blue)
                        
                        Text(location)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Mention Options
    @ViewBuilder
    private func mentionOptions() -> some View {
        VStack(spacing: 16) {
            ForEach(["friend1", "bestie", "johndoe", "sarah_smith", "mike_jones"], id: \.self) { username in
                Button(action: {
                    onStickerSelected(.mention(username))
                    dismiss()
                }) {
                    HStack {
                        Circle()
                            .fill(Color.blue.opacity(0.2))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Text(String(username.prefix(1)).uppercased())
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.blue)
                            )
                        
                        Text("@\(username)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Hashtag Options
    @ViewBuilder
    private func hashtagOptions() -> some View {
        let hashtags = ["blessed", "mood", "vibes", "nofilter", "selfie", "friends", "love", "happy", "fun", "amazing"]
        
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 12) {
            ForEach(hashtags, id: \.self) { hashtag in
                Button(action: {
                    onStickerSelected(.hashtag(hashtag))
                    dismiss()
                }) {
                    Text("#\(hashtag)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - GIF Options
    @ViewBuilder
    private func gifOptions() -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 12) {
            ForEach(["celebration", "dance", "happy", "cool", "thumbs_up", "party"], id: \.self) { gifName in
                Button(action: {
                    onStickerSelected(.gif(gifName))
                    dismiss()
                }) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.purple.opacity(0.2))
                        .frame(height: 100)
                        .overlay(
                            VStack {
                                Image(systemName: "play.rectangle")
                                    .font(.system(size: 24))
                                    .foregroundColor(.purple)
                                
                                Text(gifName.capitalized)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.purple)
                            }
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Poll Options
    @ViewBuilder
    private func pollOptions() -> some View {
        VStack(spacing: 16) {
            Button(action: {
                onStickerSelected(.poll("Which do you prefer?", ["Option A", "Option B"]))
                dismiss()
            }) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "chart.bar")
                            .foregroundColor(.blue)
                        
                        Text("Create Poll")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Which do you prefer?")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Text("Option A")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                            
                            Text("Option B")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
                .padding(16)
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Question Options
    @ViewBuilder
    private func questionOptions() -> some View {
        VStack(spacing: 16) {
            Button(action: {
                onStickerSelected(.question("Ask me anything"))
                dismiss()
            }) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(.green)
                        
                        Text("Ask Question")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    
                    Text("Ask me anything")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .padding(16)
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

#if DEBUG
struct StickerPickerView_Previews: PreviewProvider {
    static var previews: some View {
        StickerPickerView { _ in }
    }
}
#endif