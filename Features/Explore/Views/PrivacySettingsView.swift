import SwiftUI

struct PrivacySettingsView: View {
    @Binding var selectedPrivacy: StoryPrivacy
    
    @Environment(\.dismiss) private var dismiss
    @State private var customUsers: [String] = []
    @State private var newUserText = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Privacy Options
                VStack(spacing: 16) {
                    PrivacyOption(
                        title: "Everyone",
                        subtitle: "Anyone can see your story",
                        icon: "globe",
                        isSelected: isSelected(.everyone)
                    ) {
                        selectedPrivacy = .everyone
                    }
                    
                    PrivacyOption(
                        title: "Friends",
                        subtitle: "Only your friends can see your story",
                        icon: "person.2.fill",
                        isSelected: isSelected(.friends)
                    ) {
                        selectedPrivacy = .friends
                    }
                    
                    PrivacyOption(
                        title: "Close Friends",
                        subtitle: "Only your close friends can see your story",
                        icon: "heart.fill",
                        isSelected: isSelected(.closeFriends)
                    ) {
                        selectedPrivacy = .closeFriends
                    }
                    
                    PrivacyOption(
                        title: "Custom",
                        subtitle: "Choose specific people who can see your story",
                        icon: "person.3.fill",
                        isSelected: isCustomSelected()
                    ) {
                        selectedPrivacy = .custom
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Custom Users Section
                if isCustomSelected() {
                    VStack(alignment: .leading, spacing: 16) {
                        Divider()
                            .padding(.horizontal, 20)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Select People")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.primary)
                                .padding(.horizontal, 20)
                            
                            // Add User Input
                            HStack {
                                TextField("Enter username...", text: $newUserText)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                
                                Button(action: {
                                    if !newUserText.isEmpty && !customUsers.contains(newUserText) {
                                        customUsers.append(newUserText)
                                        newUserText = ""
                                        selectedPrivacy = .custom
                                    }
                                }) {
                                    Text("Add")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(Color.blue)
                                        .cornerRadius(8)
                                }
                                .disabled(newUserText.isEmpty)
                            }
                            .padding(.horizontal, 20)
                            
                            // Selected Users List
                            if !customUsers.isEmpty {
                                ScrollView {
                                    LazyVStack(spacing: 8) {
                                        ForEach(customUsers, id: \.self) { user in
                                            HStack {
                                                Circle()
                                                    .fill(Color.blue.opacity(0.2))
                                                    .frame(width: 32, height: 32)
                                                    .overlay(
                                                        Text(String(user.prefix(1)).uppercased())
                                                            .font(.system(size: 14, weight: .semibold))
                                                            .foregroundColor(.blue)
                                                    )
                                                
                                                Text("@\(user)")
                                                    .font(.system(size: 16, weight: .medium))
                                                    .foregroundColor(.primary)
                                                
                                                Spacer()
                                                
                                                Button(action: {
                                                    customUsers.removeAll { $0 == user }
                                                    selectedPrivacy = .custom
                                                }) {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .font(.system(size: 20))
                                                        .foregroundColor(.red)
                                                }
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(Color(.systemGray6))
                                            .cornerRadius(8)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                            }
                            
                            // Suggested Users
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Suggested")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 20)
                                
                                ScrollView {
                                    LazyVStack(spacing: 8) {
                                        ForEach(["john_doe", "sarah_smith", "mike_jones", "emma_wilson"], id: \.self) { user in
                                            HStack {
                                                Circle()
                                                    .fill(Color.gray.opacity(0.2))
                                                    .frame(width: 32, height: 32)
                                                    .overlay(
                                                        Text(String(user.prefix(1)).uppercased())
                                                            .font(.system(size: 14, weight: .semibold))
                                                            .foregroundColor(.gray)
                                                    )
                                                
                                                Text("@\(user)")
                                                    .font(.system(size: 16, weight: .medium))
                                                    .foregroundColor(.primary)
                                                
                                                Spacer()
                                                
                                                Button(action: {
                                                    if !customUsers.contains(user) {
                                                        customUsers.append(user)
                                                        selectedPrivacy = .custom
                                                    }
                                                }) {
                                                    Image(systemName: customUsers.contains(user) ? "checkmark.circle.fill" : "plus.circle")
                                                        .font(.system(size: 20))
                                                        .foregroundColor(customUsers.contains(user) ? .green : .blue)
                                                }
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(Color(.systemGray6))
                                            .cornerRadius(8)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                Spacer()
            }
            .navigationTitle("Story Privacy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
    }
    
    private func isSelected(_ privacy: StoryPrivacy) -> Bool {
        return selectedPrivacy == privacy
    }
    
    private func isCustomSelected() -> Bool {
        if case .custom = selectedPrivacy {
            return true
        }
        return false
    }
}

// MARK: - Privacy Option
struct PrivacyOption: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isSelected ? .blue : .gray)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                // Selection Indicator
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .blue : .gray)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#if DEBUG
struct PrivacySettingsView_Previews: PreviewProvider {
    static var previews: some View {
        PrivacySettingsView(selectedPrivacy: .constant(.everyone))
    }
}
#endif