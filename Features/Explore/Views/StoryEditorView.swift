import SwiftUI
import AVKit

struct StoryEditorView: View {
    let media: CapturedMedia
    let onComplete: (EditedStory) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var editor = StoryEditor()
    
    @State private var showingTextEditor = false
    @State private var showingStickerPicker = false
    @State private var showingMusicPicker = false
    @State private var showingPrivacySettings = false
    @State private var isDrawing = false
    @State private var currentDrawingPath: [CGPoint] = []
    @State private var selectedTextItem: StoryEditor.TextItem?
    @State private var selectedStickerItem: StoryEditor.StickerItem?
    @State private var storyText = ""
    @State private var showingColorPicker = false
    @State private var showingFontPicker = false
    
    var body: some View {
        ZStack {
            // Background Media
            mediaBackground
            
            // Editing Overlays
            editingOverlays
            
            // Drawing Canvas
            if editor.selectedTool == .drawing {
                drawingCanvas
            }
            
            // Top Navigation
            VStack {
                topNavigationBar
                
                Spacer()
                
                // Bottom Tools
                bottomToolsBar
            }
        }
        .background(Color.black)
        .navigationBarHidden(true)
        .statusBarHidden()
        .sheet(isPresented: $showingTextEditor) {
            TextEditorSheet(
                text: $storyText,
                selectedColor: $editor.selectedTextColor,
                selectedFont: $editor.selectedTextFont
            ) { text in
                if !text.isEmpty {
                    editor.addTextItem(text, at: CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2))
                }
            }
        }
        .sheet(isPresented: $showingStickerPicker) {
            StickerPickerView { stickerType in
                editor.addStickerItem(stickerType, at: CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2))
            }
        }
        .sheet(isPresented: $showingMusicPicker) {
            MusicSelectorView(selectedMusic: $editor.selectedMusic)
        }
        .sheet(isPresented: $showingPrivacySettings) {
            PrivacySettingsView(selectedPrivacy: $editor.storyPrivacy)
        }
    }
    
    // MARK: - Media Background
    @ViewBuilder
    private var mediaBackground: some View {
        GeometryReader { geometry in
            switch media.type {
            case .photo:
                if let image = media.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                }
            case .video, .boomerang:
                if let videoURL = media.videoURL {
                    VideoPlayer(player: AVPlayer(url: videoURL))
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                }
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Editing Overlays
    private var editingOverlays: some View {
        ZStack {
            // Text Items
            ForEach(editor.textItems) { textItem in
                DraggableText(
                    item: textItem,
                    isSelected: selectedTextItem?.id == textItem.id,
                    onTap: { selectedTextItem = textItem },
                    onDelete: { editor.removeTextItem(textItem) }
                )
            }
            
            // Sticker Items
            ForEach(editor.stickerItems) { stickerItem in
                DraggableSticker(
                    item: stickerItem,
                    isSelected: selectedStickerItem?.id == stickerItem.id,
                    onTap: { selectedStickerItem = stickerItem },
                    onDelete: { editor.removeStickerItem(stickerItem) }
                )
            }
            
            // Drawing Paths
            ForEach(editor.drawingPaths) { path in
                DrawingPathView(path: path)
            }
            
            // Music Indicator
            if let music = editor.selectedMusic {
                musicIndicatorView(music: music)
            }
        }
    }
    
    // MARK: - Music Indicator View
    private func musicIndicatorView(music: MusicTrack) -> some View {
        VStack {
            HStack {
                Spacer()
                
                HStack(spacing: 8) {
                    Image(systemName: "music.note")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(music.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text(music.artist)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.7))
                .cornerRadius(20)
                .padding(.trailing, 20)
            }
            
            Spacer()
        }
        .padding(.top, 100)
    }
    
    // MARK: - Drawing Canvas
    private var drawingCanvas: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                // Draw existing paths
                for path in editor.drawingPaths {
                    drawPath(path, in: context)
                }
                
                // Draw current path
                if !currentDrawingPath.isEmpty {
                    drawCurrentPath(in: context)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        currentDrawingPath.append(value.location)
                    }
                    .onEnded { _ in
                        if !currentDrawingPath.isEmpty {
                            editor.addDrawingPath(currentDrawingPath)
                            currentDrawingPath.removeAll()
                        }
                    }
            )
        }
    }
    
    // MARK: - Drawing Helper Methods
    private func drawPath(_ path: StoryEditor.DrawingPath, in context: GraphicsContext) {
        guard !path.points.isEmpty else { return }
        
        var cgPath = Path()
        cgPath.move(to: path.points[0])
        
        for point in path.points.dropFirst() {
            cgPath.addLine(to: point)
        }
        
        context.stroke(
            cgPath,
            with: .color(path.color),
            style: StrokeStyle(lineWidth: path.width, lineCap: .round, lineJoin: .round)
        )
    }
    
    private func drawCurrentPath(in context: GraphicsContext) {
        guard !currentDrawingPath.isEmpty else { return }
        
        var currentPath = Path()
        currentPath.move(to: currentDrawingPath[0])
        
        for point in currentDrawingPath.dropFirst() {
            currentPath.addLine(to: point)
        }
        
        context.stroke(
            currentPath,
            with: .color(editor.drawingColor),
            style: StrokeStyle(lineWidth: editor.drawingWidth, lineCap: .round, lineJoin: .round)
        )
    }
    
    // MARK: - Top Navigation
    private var topNavigationBar: some View {
        HStack {
            // Back Button
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            // Clear All Button
            if hasContent {
                Button(action: {
                    editor.clearAll()
                }) {
                    Text("Clear All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(20)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            Spacer()
            
            // Privacy Settings
            Button(action: {
                showingPrivacySettings = true
            }) {
                Image(systemName: "lock.circle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
    }
    
    // MARK: - Bottom Tools
    private var bottomToolsBar: some View {
        VStack(spacing: 20) {
            // Tool Selection
            toolSelectionButtons
            
            // Drawing Controls (when drawing tool is selected)
            if editor.selectedTool == .drawing {
                drawingControls
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // Post Button
            postButton
        }
        .padding(.bottom, 50)
    }
    
    // MARK: - Tool Selection Buttons
    private var toolSelectionButtons: some View {
        HStack(spacing: 30) {
            // Text Tool
            ToolButton(
                icon: "textformat",
                title: "Text",
                isSelected: editor.selectedTool == .text,
                color: .white
            ) {
                editor.selectedTool = .text
                showingTextEditor = true
            }
            
            // Sticker Tool
            ToolButton(
                icon: "face.smiling",
                title: "Stickers",
                isSelected: editor.selectedTool == .sticker,
                color: .yellow
            ) {
                editor.selectedTool = .sticker
                showingStickerPicker = true
            }
            
            // Drawing Tool
            ToolButton(
                icon: "pencil.tip",
                title: "Draw",
                isSelected: editor.selectedTool == .drawing,
                color: .red
            ) {
                editor.selectedTool = editor.selectedTool == .drawing ? .none : .drawing
            }
            
            // Music Tool
            ToolButton(
                icon: "music.note",
                title: "Music",
                isSelected: editor.selectedMusic != nil,
                color: .green
            ) {
                showingMusicPicker = true
            }
        }
    }
    
    // MARK: - Post Button
    private var postButton: some View {
        Button(action: {
            postStory()
        }) {
            HStack(spacing: 12) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 18, weight: .medium))
                
                Text("Share to Story")
                    .font(.system(size: 18, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color.blue, Color.blue.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(25)
            .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 20)
    }
    
    // MARK: - Drawing Controls
    private var drawingControls: some View {
        VStack(spacing: 12) {
            // Color Picker
            colorPicker
            
            // Width Slider
            widthSlider
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.black.opacity(0.7))
        .cornerRadius(20)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Color Picker
    private var colorPicker: some View {
        HStack(spacing: 12) {
            let colors: [Color] = [.white, .black, .red, .blue, .green, .yellow, .purple, .orange]
            
            ForEach(colors, id: \.self) { color in
                Circle()
                    .fill(color)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Circle()
                            .stroke(editor.drawingColor == color ? Color.white : Color.clear, lineWidth: 2)
                    )
                    .onTapGesture {
                        editor.drawingColor = color
                    }
            }
        }
    }
    
    // MARK: - Width Slider
    private var widthSlider: some View {
        HStack {
            Text("Width")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
            
            Slider(value: $editor.drawingWidth, in: 1...20, step: 1)
                .accentColor(.white)
            
            Text("\(Int(editor.drawingWidth))")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .frame(width: 30)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Computed Properties
    private var hasContent: Bool {
        !editor.textItems.isEmpty || !editor.stickerItems.isEmpty || !editor.drawingPaths.isEmpty
    }
    
    // MARK: - Functions
    private func postStory() {
        let editedStory = EditedStory(
            media: media,
            text: nil,
            stickers: editor.stickerItems.map { item in
                let (stickerType, content) = convertStickerType(item.type)
                return StorySticker(
                    id: item.id.uuidString,
                    type: stickerType,
                    position: item.position,
                    rotation: item.rotation,
                    scale: item.scale,
                    content: content
                )
            },
            music: editor.selectedMusic,
            privacy: editor.storyPrivacy
        )
        
        onComplete(editedStory)
    }
    
    private func convertStickerType(_ type: StoryEditor.StickerItem.StickerType) -> (StorySticker.StickerType, String?) {
        switch type {
        case .emoji(let emoji):
            return (.emoji, emoji)
        case .location(let location):
            return (.location, location)
        case .mention(let mention):
            return (.mention, mention)
        case .hashtag(let hashtag):
            return (.hashtag, hashtag)
        case .gif(let gifURL):
            return (.gif, gifURL)
        case .poll(let question, let options):
            return (.poll, question)
        case .question(let question):
            return (.question, question)
        case .music(let track):
            return (.music, track.title)
        }
    }
}

// MARK: - Tool Button
struct ToolButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(isSelected ? color : .white.opacity(0.7))
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? color : .white.opacity(0.7))
            }
            .scaleEffect(isSelected ? 1.1 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Draggable Text
struct DraggableText: View {
    @State var item: StoryEditor.TextItem
    let isSelected: Bool
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        Text(item.text)
            .font(item.font.systemFont)
            .foregroundColor(item.color)
            .padding(8)
            .background(
                isSelected ? Color.white.opacity(0.2) : Color.clear
            )
            .cornerRadius(8)
            .scaleEffect(item.scale)
            .rotationEffect(.degrees(item.rotation))
            .position(item.position)
            .onTapGesture {
                onTap()
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        item.position = value.location
                    }
            )
            .contextMenu {
                Button("Delete", role: .destructive) {
                    onDelete()
                }
            }
    }
}

// MARK: - Draggable Sticker
struct DraggableSticker: View {
    @State var item: StoryEditor.StickerItem
    let isSelected: Bool
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        stickerContent
            .padding(8)
            .background(
                isSelected ? Color.white.opacity(0.2) : Color.clear
            )
            .cornerRadius(8)
            .scaleEffect(item.scale)
            .rotationEffect(.degrees(item.rotation))
            .position(item.position)
            .onTapGesture {
                onTap()
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        item.position = value.location
                    }
            )
            .contextMenu {
                Button("Delete", role: .destructive) {
                    onDelete()
                }
            }
    }
    
    @ViewBuilder
    private var stickerContent: some View {
        switch item.type {
        case .emoji(let emoji):
            Text(emoji)
                .font(.system(size: 40))
        case .location(let location):
            locationSticker(location)
        case .mention(let mention):
            Text("@\(mention)")
                .foregroundColor(.blue)
                .font(.system(size: 16, weight: .semibold))
        case .hashtag(let hashtag):
            Text("#\(hashtag)")
                .foregroundColor(.blue)
                .font(.system(size: 16, weight: .semibold))
        case .gif(let gifName):
            gifSticker
        case .poll(let question, let options):
            pollSticker(question: question, options: options)
        case .question(let question):
            questionSticker(question)
        case .music(let track):
            musicSticker(track)
        }
    }
    
    private func locationSticker(_ location: String) -> some View {
        HStack {
            Image(systemName: "location.fill")
                .foregroundColor(.white)
            Text(location)
                .foregroundColor(.white)
        }
        .padding(8)
        .background(Color.black.opacity(0.7))
        .cornerRadius(20)
    }
    
    private var gifSticker: some View {
        Rectangle()
            .fill(Color.purple.opacity(0.3))
            .frame(width: 100, height: 100)
            .overlay(
                Text("GIF")
                    .foregroundColor(.white)
                    .font(.system(size: 14, weight: .bold))
            )
            .cornerRadius(8)
    }
    
    private func pollSticker(question: String, options: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(question)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .semibold))
            
            ForEach(options, id: \.self) { option in
                Text(option)
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color.black.opacity(0.7))
        .cornerRadius(16)
    }
    
    private func questionSticker(_ question: String) -> some View {
        VStack {
            Text("Ask me a question")
                .foregroundColor(.white)
                .font(.system(size: 12, weight: .medium))
            
            Text(question)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .semibold))
        }
        .padding(12)
        .background(Color.black.opacity(0.7))
        .cornerRadius(16)
    }
    
    private func musicSticker(_ track: MusicTrack) -> some View {
        HStack {
            Image(systemName: "music.note")
                .foregroundColor(.white)
            
            VStack(alignment: .leading) {
                Text(track.title)
                    .foregroundColor(.white)
                    .font(.system(size: 14, weight: .semibold))
                
                Text(track.artist)
                    .foregroundColor(.white.opacity(0.8))
                    .font(.system(size: 12))
            }
        }
        .padding(8)
        .background(Color.black.opacity(0.7))
        .cornerRadius(20)
    }
}

// MARK: - Drawing Path View
struct DrawingPathView: View {
    let path: StoryEditor.DrawingPath
    
    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                guard !path.points.isEmpty else { return }
                
                var cgPath = Path()
                cgPath.move(to: path.points[0])
                
                for point in path.points.dropFirst() {
                    cgPath.addLine(to: point)
                }
                
                context.stroke(
                    cgPath,
                    with: .color(path.color),
                    style: StrokeStyle(lineWidth: path.width, lineCap: .round, lineJoin: .round)
                )
            }
        }
    }
}

#if DEBUG
struct StoryEditorView_Previews: PreviewProvider {
    static var previews: some View {
        StoryEditorView(
            media: CapturedMedia(type: .photo, image: UIImage(systemName: "photo")!),
            onComplete: { _ in }
        )
        .environmentObject(ThemeManager.shared)
    }
}
#endif