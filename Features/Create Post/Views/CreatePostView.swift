import SwiftUI
import PhotosUI

struct CreatePostView: View {
    // MARK: - Properties
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CreatePostViewModel()
    @EnvironmentObject private var themeManager: ThemeManager
    
    // Profile & Content States
    @State private var profileImage: Image? = Image("user-profile-image")
    @State private var profilePhotoItem: PhotosPickerItem?
    @State private var content = ""
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var selectedImages: [Image] = []
    @State private var selectedVideo: PhotosPickerItem?
    @State private var selectedVideoThumbnail: Image?
    
    // UI States
    @State private var isLoading = false
    @State private var showingCamera = false
    @State private var showingLocationPicker = false
    @State private var showingTagPeople = false
    @State private var showingFeeling = false
    @State private var showingBackground = false
    @State private var currentBackground: BackgroundType = .none
    @State private var selectedPrivacy: PrivacyType = .public
    @State private var selectedFeeling: FeelingType?
    @State private var selectedLocation: String?
    @State private var taggedPeople: [String] = []
    
    // Animation States
    @State private var keyboardHeight: CGFloat = 0
    @State private var textEditorHeight: CGFloat = 120
    @State private var isTextExpanded = false
    
    // Haptic Feedback Generator
    private let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        // Header with profile and privacy
                        headerSection
                        
                        Divider()
                            .padding(.vertical, 16)
                        
                        // Main content area
                        VStack(spacing: 20) {
                            // Text input with dynamic sizing
                            textInputSection
                            
                            // Media content
                            mediaContentSection
                            
                            // Action buttons section
                            actionButtonsSection
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 20)
                    }
                }
                .background(themeManager.currentTheme.backgroundColor)
                .navigationBarHidden(true)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .sheet(isPresented: $showingCamera) {
            CameraView(videoURL: .constant(nil))
        }
        .sheet(isPresented: $showingLocationPicker) {
            LocationPickerView(selectedLocation: $selectedLocation)
        }
        .sheet(isPresented: $showingTagPeople) {
            TagPeopleView(taggedPeople: $taggedPeople)
        }
        .sheet(isPresented: $showingFeeling) {
            FeelingPickerView(selectedFeeling: $selectedFeeling)
        }
        .sheet(isPresented: $showingBackground) {
            BackgroundPickerView(selectedBackground: $currentBackground)
        }
        .onChange(of: selectedPhotos) { handlePhotosChange($0) }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
            if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue {
                keyboardHeight = keyboardFrame.cgRectValue.height
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardHeight = 0
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack(spacing: 16) {
            // Close button
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.primary)
                    .frame(width: 40, height: 40)
                    .background(Color(.systemGray6))
                    .clipShape(Circle())
            }
            
            VStack(spacing: 4) {
                Text("Create Post")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)
                
                if let feeling = selectedFeeling {
                    Text("feeling \(feeling.rawValue)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Post button
            Button(action: createPost) {
                HStack(spacing: 8) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("Post")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(
                    canPost ? 
                    themeManager.currentTheme.primaryColor : 
                    Color.gray.opacity(0.4)
                )
                .clipShape(Capsule())
            }
            .disabled(!canPost || isLoading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    // MARK: - Text Input Section
    private var textInputSection: some View {
        VStack(spacing: 16) {
            // Profile and privacy row
            HStack(spacing: 12) {
                profileImage?
                    .resizable()
                    .scaledToFill()
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 1))
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("keontapeat")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        if !taggedPeople.isEmpty {
                            Text("with \(taggedPeople.joined(separator: ", "))")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Privacy selector
                    Menu {
                        ForEach(PrivacyType.allCases, id: \.self) { privacy in
                            Button(action: { selectedPrivacy = privacy }) {
                                Label(privacy.displayName, systemImage: privacy.iconName)
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: selectedPrivacy.iconName)
                                .font(.system(size: 12))
                            Text(selectedPrivacy.displayName)
                                .font(.system(size: 12, weight: .medium))
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10))
                        }
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.systemGray6))
                        .clipShape(Capsule())
                    }
                }
                
                Spacer()
            }
            
            // Text input with background
            ZStack {
                if currentBackground != .none {
                    currentBackground.backgroundView
                        .cornerRadius(16)
                        .frame(height: max(textEditorHeight, 200))
                }
                
                TextEditor(text: $content)
                    .font(.system(size: 18))
                    .foregroundColor(currentBackground != .none ? .white : .primary)
                    .background(Color.clear)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: textEditorHeight)
                    .padding(16)
                    .background(
                        currentBackground == .none ? 
                        Color(.systemGray6) : 
                        Color.clear
                    )
                    .cornerRadius(16)
                    .overlay(
                        Group {
                            if content.isEmpty {
                                VStack {
                                    Text("What's on your mind?")
                                        .font(.system(size: 18))
                                        .foregroundColor(
                                            currentBackground != .none ? 
                                            .white.opacity(0.8) : 
                                            .secondary
                                        )
                                        .padding(.horizontal, 20)
                                        .padding(.top, 24)
                                        .allowsHitTesting(false)
                                    Spacer()
                                }
                            }
                        }
                    )
                    .onTapGesture {
                        if !isTextExpanded {
                            withAnimation(.spring()) {
                                textEditorHeight = 200
                                isTextExpanded = true
                            }
                        }
                    }
            }
            
            // Tags and location display
            if selectedLocation != nil || !taggedPeople.isEmpty {
                HStack {
                    if let location = selectedLocation {
                        HStack(spacing: 4) {
                            Image(systemName: "location")
                                .font(.system(size: 12))
                            Text("at \(location)")
                                .font(.system(size: 14))
                        }
                        .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Media Content Section
    private var mediaContentSection: some View {
        VStack(spacing: 16) {
            // Photo grid
            if !selectedImages.isEmpty {
                PhotoGridView(images: selectedImages) { index in
                    removePhoto(at: index)
                }
            }
            
            // Video thumbnail
            if let videoThumbnail = selectedVideoThumbnail {
                VideoThumbnailView(thumbnail: videoThumbnail) {
                    removeVideo()
                }
            }
        }
    }
    
    // MARK: - Action Buttons Section
    private var actionButtonsSection: some View {
        VStack(spacing: 16) {
            // Quick actions
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                QuickActionCard(
                    icon: "photo.fill",
                    title: "Photo/Video",
                    color: .green,
                    action: { showPhotosPicker() }
                )
                
                QuickActionCard(
                    icon: "camera.fill",
                    title: "Camera",
                    color: .blue,
                    action: { showingCamera = true }
                )
                
                QuickActionCard(
                    icon: "location.fill",
                    title: "Check in",
                    color: .red,
                    action: { showingLocationPicker = true }
                )
                
                QuickActionCard(
                    icon: "person.2.fill",
                    title: "Tag people",
                    color: .purple,
                    action: { showingTagPeople = true }
                )
                
                QuickActionCard(
                    icon: "face.smiling.fill",
                    title: "Feeling",
                    color: .orange,
                    action: { showingFeeling = true }
                )
                
                QuickActionCard(
                    icon: "paintbrush.fill",
                    title: "Background",
                    color: .pink,
                    action: { showingBackground = true }
                )
            }
            
            // Advanced options
            if isTextExpanded {
                VStack(spacing: 12) {
                    Divider()
                    
                    HStack {
                        Text("Advanced Options")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        Spacer()
                    }
                    
                    // Schedule post toggle
                    HStack {
                        Image(systemName: "clock")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                        Text("Schedule Post")
                            .font(.system(size: 14))
                            .foregroundColor(.primary)
                        Spacer()
                        Toggle("", isOn: .constant(false))
                            .scaleEffect(0.8)
                    }
                    
                    // Turn off commenting toggle
                    HStack {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                        Text("Turn off commenting")
                            .font(.system(size: 14))
                            .foregroundColor(.primary)
                        Spacer()
                        Toggle("", isOn: .constant(false))
                            .scaleEffect(0.8)
                    }
                }
                .padding(.top, 8)
            }
        }
    }
    
    // MARK: - Helper Properties
    private var canPost: Bool {
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || 
        !selectedImages.isEmpty || 
        selectedVideoThumbnail != nil
    }
    
    // MARK: - Helper Methods
    private func showPhotosPicker() {
        // This would trigger the photos picker
        // For now, we'll simulate adding some photos
        impactGenerator.impactOccurred()
    }
    
    private func handlePhotosChange(_ items: [PhotosPickerItem]) {
        Task {
            var newImages: [Image] = []
            for item in items {
                if let image = try? await item.loadTransferable(type: Image.self) {
                    newImages.append(image)
                }
            }
            await MainActor.run {
                withAnimation(.spring()) {
                    selectedImages = newImages
                }
            }
        }
    }
    
    private func removePhoto(at index: Int) {
        withAnimation(.spring()) {
            selectedImages.remove(at: index)
            selectedPhotos.remove(at: index)
        }
    }
    
    private func removeVideo() {
        withAnimation(.spring()) {
            selectedVideo = nil
            selectedVideoThumbnail = nil
        }
    }
    
    private func createPost() {
        isLoading = true
        impactGenerator.impactOccurred()
        
        // Simulate posting delay
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await MainActor.run {
                isLoading = false
                dismiss()
            }
        }
    }
}

// MARK: - Supporting Views
struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(color)
                    .clipShape(Circle())
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PhotoGridView: View {
    let images: [Image]
    let onRemove: (Int) -> Void
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: images.count == 1 ? 1 : 2), spacing: 8) {
            ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                ZStack(alignment: .topTrailing) {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(height: images.count == 1 ? 300 : 150)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .clipped()
                    
                    Button(action: { onRemove(index) }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                    }
                    .padding(8)
                }
            }
        }
    }
}

struct VideoThumbnailView: View {
    let thumbnail: Image
    let onRemove: () -> Void
    
    var body: some View {
        ZStack {
            thumbnail
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .clipped()
            
            // Play button overlay
            Image(systemName: "play.circle.fill")
                .font(.system(size: 50))
                .foregroundColor(.white)
                .shadow(radius: 10)
            
            // Remove button
            VStack {
                HStack {
                    Spacer()
                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                    }
                    .padding(8)
                }
                Spacer()
            }
        }
    }
}

// MARK: - Supporting Types
enum PrivacyType: String, CaseIterable {
    case `public` = "Public"
    case friends = "Friends"
    case onlyMe = "Only Me"
    case custom = "Custom"
    
    var displayName: String { rawValue }
    var iconName: String {
        switch self {
        case .public: return "globe"
        case .friends: return "person.2"
        case .onlyMe: return "lock"
        case .custom: return "gearshape"
        }
    }
}

enum FeelingType: String, CaseIterable {
    case happy = "happy 😊"
    case excited = "excited 🤩"
    case grateful = "grateful 🙏"
    case blessed = "blessed ✨"
    case motivated = "motivated 💪"
    case peaceful = "peaceful 🧘‍♂️"
}

enum BackgroundType: String, CaseIterable {
    case none = "None"
    case gradient1 = "Sunset"
    case gradient2 = "Ocean"
    case gradient3 = "Forest"
    case gradient4 = "Purple"
    
    var backgroundView: some View {
        switch self {
        case .none:
            return AnyView(Color.clear)
        case .gradient1:
            return AnyView(
                LinearGradient(
                    colors: [.orange, .pink, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        case .gradient2:
            return AnyView(
                LinearGradient(
                    colors: [.blue, .cyan, .mint],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        case .gradient3:
            return AnyView(
                LinearGradient(
                    colors: [.green, .mint, .teal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        case .gradient4:
            return AnyView(
                LinearGradient(
                    colors: [.purple, .pink, .blue],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
}

// MARK: - Supporting Sheet Views
struct LocationPickerView: View {
    @Binding var selectedLocation: String?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(["New York, NY", "Los Angeles, CA", "Chicago, IL", "Houston, TX"], id: \.self) { location in
                    Button(action: {
                        selectedLocation = location
                        dismiss()
                    }) {
                        Text(location)
                    }
                }
            }
            .navigationTitle("Add Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct TagPeopleView: View {
    @Binding var taggedPeople: [String]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(["John Doe", "Jane Smith", "Mike Johnson", "Sarah Wilson"], id: \.self) { person in
                    Button(action: {
                        if !taggedPeople.contains(person) {
                            taggedPeople.append(person)
                        }
                        dismiss()
                    }) {
                        Text(person)
                    }
                }
            }
            .navigationTitle("Tag People")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct FeelingPickerView: View {
    @Binding var selectedFeeling: FeelingType?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(FeelingType.allCases, id: \.self) { feeling in
                    Button(action: {
                        selectedFeeling = feeling
                        dismiss()
                    }) {
                        Text(feeling.rawValue)
                    }
                }
            }
            .navigationTitle("How are you feeling?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct BackgroundPickerView: View {
    @Binding var selectedBackground: BackgroundType
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    ForEach(BackgroundType.allCases, id: \.self) { background in
                        Button(action: {
                            selectedBackground = background
                            dismiss()
                        }) {
                            VStack {
                                background.backgroundView
                                    .frame(height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(
                                                selectedBackground == background ? .blue : .clear,
                                                lineWidth: 2
                                            )
                                    )
                                
                                Text(background.rawValue)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.primary)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding()
            }
            .navigationTitle("Background")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Preview
struct CreatePostView_Previews: PreviewProvider {
    static var previews: some View {
        CreatePostView()
            .environmentObject(ThemeManager())
    }
}