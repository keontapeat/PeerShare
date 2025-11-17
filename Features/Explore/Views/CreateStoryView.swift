import SwiftUI
import AVFoundation
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins
import PhotosUI

struct CreateStoryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var boomerangManager = BoomerangManager()
    @StateObject private var storyEditor = StoryEditor()
    
    @State private var selectedMode: CameraMode = .photo
    @State private var isRecording = false
    @State private var recordingTimer: Timer?
    @State private var recordingDuration: TimeInterval = 0
    @State private var capturedMedia: CapturedMedia?
    @State private var showingEditor = false
    @State private var flashMode: AVCaptureDevice.FlashMode = .off
    @State private var cameraPosition: AVCaptureDevice.Position = .back
    @State private var selectedFilter: CameraFilter = .none
    @State private var showingFilters = false
    @State private var showingAREffects = false
    @State private var showingMusicSelector = false
    @State private var selectedMusic: MusicTrack?
    @State private var showingPhotoLibrary = false
    @State private var zoomLevel: CGFloat = 1.0
    @State private var focusPoint: CGPoint = .zero
    @State private var showFocusIndicator = false
    
    private let maxRecordingDuration: TimeInterval = 15.0
    private let boomerangDuration: TimeInterval = 3.0
    
    var body: some View {
        ZStack {
            // Camera Preview
            CameraPreview(session: cameraManager.session)
                .ignoresSafeArea()
                .scaleEffect(zoomLevel)
                .onTapGesture { location in
                    focusCamera(at: location)
                }
                .gesture(
                    MagnificationGesture()
                        .onChanged { value in
                            zoomLevel = max(1.0, min(value, 10.0))
                        }
                )
            
            // Focus Indicator
            if showFocusIndicator {
                FocusIndicator()
                    .position(focusPoint)
                    .animation(.easeInOut(duration: 0.3), value: showFocusIndicator)
            }
            
            // Filter Overlay
            if selectedFilter != .none {
                Rectangle()
                    .fill(selectedFilter.overlay)
                    .ignoresSafeArea()
                    .blendMode(.overlay)
                    .opacity(0.3)
            }
            
            // Top Controls
            VStack {
                topControlsBar
                
                Spacer()
                
                // Bottom Interface
                bottomInterface
            }
            .padding(.vertical, 50)
        }
        .background(Color.black)
        .navigationBarHidden(true)
        .statusBarHidden()
        .onAppear {
            setupCamera()
        }
        .onDisappear {
            cameraManager.stopSession()
        }
        .fullScreenCover(isPresented: $showingEditor) {
            if let media = capturedMedia {
                StoryEditorView(media: media) { editedStory in
                    // Handle story posting
                    postStory(editedStory)
                }
            }
        }
        .sheet(isPresented: $showingMusicSelector) {
            MusicSelectorView(selectedMusic: $selectedMusic)
        }
        .sheet(isPresented: $showingPhotoLibrary) {
            PhotoLibraryPicker { selectedImage in
                if let image = selectedImage {
                    capturedMedia = CapturedMedia(type: .photo, image: image)
                    showingEditor = true
                }
            }
        }
    }
    
    // MARK: - Top Controls
    private var topControlsBar: some View {
        HStack {
            // Close Button
            Button(action: {
                dismiss()
            }) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.5))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(ScaleButtonStyle())
            
            Spacer()
            
            // Camera Mode Selector
            cameraModeSelector
            
            Spacer()
            
            // Settings Button
            Button(action: {
                showingAREffects = true
            }) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.5))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "face.smiling")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.horizontal, 20)
    }
    
    private var cameraModeSelector: some View {
        HStack(spacing: 20) {
            ForEach(CameraMode.allCases, id: \.self) { mode in
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedMode = mode
                    }
                    
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(selectedMode == mode ? .white : .white.opacity(0.6))
                        
                        Text(mode.title)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(selectedMode == mode ? .white : .white.opacity(0.6))
                    }
                    .scaleEffect(selectedMode == mode ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedMode == mode)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.5))
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Bottom Interface
    private var bottomInterface: some View {
        VStack(spacing: 20) {
            // Filters Row
            if showingFilters {
                filtersRow
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // Main Controls
            HStack(spacing: 30) {
                // Photo Library Button
                Button(action: {
                    showingPhotoLibrary = true
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.5))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                
                Spacer()
                
                // Main Capture Button
                captureButton
                
                Spacer()
                
                // Camera Flip Button
                Button(action: {
                    flipCamera()
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.5))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.horizontal, 40)
            
            // Additional Controls
            HStack(spacing: 40) {
                // Flash Button
                Button(action: {
                    toggleFlash()
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: flashMode == .off ? "bolt.slash" : "bolt.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(flashMode == .off ? .white.opacity(0.6) : .yellow)
                        
                        Text("Flash")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                
                // Filters Button
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        showingFilters.toggle()
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: "camera.filters")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(showingFilters ? .blue : .white.opacity(0.6))
                        
                        Text("Filters")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                
                // Music Button
                Button(action: {
                    showingMusicSelector = true
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: selectedMusic != nil ? "music.note" : "music.note.list")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(selectedMusic != nil ? .green : .white.opacity(0.6))
                        
                        Text("Music")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                
                // Timer Button
                Button(action: {
                    // Add timer functionality
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: "timer")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("Timer")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Capture Button
    private var captureButton: some View {
        ZStack {
            // Outer Ring
            Circle()
                .stroke(Color.white, lineWidth: 4)
                .frame(width: 80, height: 80)
                .scaleEffect(isRecording ? 1.2 : 1.0)
                .opacity(isRecording ? 0.8 : 1.0)
            
            // Inner Circle
            Circle()
                .fill(isRecording ? Color.red : Color.white)
                .frame(width: isRecording ? 40 : 65, height: isRecording ? 40 : 65)
                .scaleEffect(isRecording ? 1.0 : 1.0)
            
            // Recording Animation
            if isRecording {
                Circle()
                    .stroke(Color.red.opacity(0.3), lineWidth: 2)
                    .frame(width: 90, height: 90)
                    .scaleEffect(isRecording ? 1.5 : 1.0)
                    .opacity(isRecording ? 0 : 1.0)
                    .animation(.easeOut(duration: 1.0).repeatForever(autoreverses: false), value: isRecording)
            }
            
            // Boomerang Progress Ring
            if selectedMode == .boomerang && isRecording {
                Circle()
                    .trim(from: 0, to: CGFloat(recordingDuration / boomerangDuration))
                    .stroke(Color.purple, lineWidth: 3)
                    .frame(width: 85, height: 85)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.1), value: recordingDuration)
            }
        }
        .onTapGesture {
            handleCapture()
        }
        .onLongPressGesture(minimumDuration: 0.1) {
            if selectedMode == .video {
                startVideoRecording()
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isRecording)
    }
    
    // MARK: - Filters Row
    private var filtersRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(CameraFilter.allCases, id: \.self) { filter in
                    Button(action: {
                        selectedFilter = filter
                        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                        impactFeedback.impactOccurred()
                    }) {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(filter.previewColor)
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Circle()
                                        .stroke(selectedFilter == filter ? Color.white : Color.clear, lineWidth: 2)
                                )
                                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                            
                            Text(filter.title)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(selectedFilter == filter ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedFilter == filter)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Functions
    private func setupCamera() {
        Task {
            await cameraManager.setupSession()
            await cameraManager.startSession()
        }
    }
    
    private func handleCapture() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
        
        switch selectedMode {
        case .photo:
            capturePhoto()
        case .video:
            if isRecording {
                stopVideoRecording()
            } else {
                startVideoRecording()
            }
        case .boomerang:
            captureBoomerang()
        case .reels:
            startReelsRecording()
        }
    }
    
    private func capturePhoto() {
        Task {
            if let image = await cameraManager.capturePhoto() {
                let processedImage = applyFilter(to: image)
                capturedMedia = CapturedMedia(type: .photo, image: processedImage)
                showingEditor = true
            }
        }
    }
    
    private func startVideoRecording() {
        isRecording = true
        recordingDuration = 0
        
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            recordingDuration += 0.1
            if recordingDuration >= maxRecordingDuration {
                stopVideoRecording()
            }
        }
        
        Task {
            await cameraManager.startVideoRecording()
        }
    }
    
    private func stopVideoRecording() {
        isRecording = false
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        Task {
            if let videoURL = await cameraManager.stopVideoRecording() {
                capturedMedia = CapturedMedia(type: .video, videoURL: videoURL)
                showingEditor = true
            }
        }
    }
    
    private func captureBoomerang() {
        isRecording = true
        recordingDuration = 0
        
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            recordingDuration += 0.1
            if recordingDuration >= boomerangDuration {
                stopBoomerangRecording()
            }
        }
        
        Task {
            await boomerangManager.startCapture()
        }
    }
    
    private func stopBoomerangRecording() {
        isRecording = false
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        Task {
            if let boomerangURL = await boomerangManager.finishCapture() {
                capturedMedia = CapturedMedia(type: .boomerang, videoURL: boomerangURL)
                showingEditor = true
            }
        }
    }
    
    private func startReelsRecording() {
        // Implement Reels recording logic
        startVideoRecording()
    }
    
    private func flipCamera() {
        cameraPosition = cameraPosition == .back ? .front : .back
        Task {
            await cameraManager.flipCamera()
        }
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    private func toggleFlash() {
        flashMode = flashMode == .off ? .on : .off
        cameraManager.setFlashMode(flashMode)
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    private func focusCamera(at point: CGPoint) {
        focusPoint = point
        showFocusIndicator = true
        
        Task {
            await cameraManager.focus(at: point)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            showFocusIndicator = false
        }
    }
    
    private func applyFilter(to image: UIImage) -> UIImage {
        guard selectedFilter != .none else { return image }
        
        let context = CIContext()
        guard let ciImage = CIImage(image: image) else { return image }
        
        let filter = selectedFilter.ciFilter
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        
        guard let outputImage = filter.outputImage,
              let cgImage = context.createCGImage(outputImage, from: outputImage.extent) else {
            return image
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    private func postStory(_ story: EditedStory) {
        // Implement story posting logic
        dismiss()
    }
}

// MARK: - Supporting Types
enum CameraMode: String, CaseIterable {
    case photo = "Photo"
    case video = "Video"
    case boomerang = "Boomerang"
    case reels = "Reels"
    
    var title: String { rawValue }
    
    var icon: String {
        switch self {
        case .photo: return "camera.fill"
        case .video: return "video.fill"
        case .boomerang: return "infinity"
        case .reels: return "play.rectangle.fill"
        }
    }
}

enum CameraFilter: String, CaseIterable {
    case none = "None"
    case vintage = "Vintage"
    case dramatic = "Dramatic"
    case vivid = "Vivid"
    case noir = "Noir"
    case warm = "Warm"
    case cool = "Cool"
    case fade = "Fade"
    
    var title: String { rawValue }
    
    var previewColor: Color {
        switch self {
        case .none: return .gray
        case .vintage: return .orange
        case .dramatic: return .red
        case .vivid: return .green
        case .noir: return .black
        case .warm: return .yellow
        case .cool: return .blue
        case .fade: return .purple
        }
    }
    
    var overlay: Color {
        switch self {
        case .none: return .clear
        case .vintage: return .orange
        case .dramatic: return .red
        case .vivid: return .green
        case .noir: return .black
        case .warm: return .yellow
        case .cool: return .blue
        case .fade: return .purple
        }
    }
    
    var ciFilter: CIFilter {
        switch self {
        case .none: return CIFilter()
        case .vintage: return CIFilter.sepiaTone()
        case .dramatic: return CIFilter.vibrance()
        case .vivid: return CIFilter.colorControls()
        case .noir: return CIFilter.colorMonochrome()
        case .warm: return CIFilter.temperatureAndTint()
        case .cool: return CIFilter.temperatureAndTint()
        case .fade: return CIFilter.exposureAdjust()
        }
    }
}

struct CapturedMedia {
    let type: MediaType
    let image: UIImage?
    let videoURL: URL?
    
    enum MediaType {
        case photo, video, boomerang
    }
    
    init(type: MediaType, image: UIImage? = nil, videoURL: URL? = nil) {
        self.type = type
        self.image = image
        self.videoURL = videoURL
    }
}

struct MusicTrack {
    let id: String
    let title: String
    let artist: String
    let duration: TimeInterval
    let audioURL: URL
}

struct EditedStory {
    let media: CapturedMedia
    let text: String?
    let stickers: [StorySticker]
    let music: MusicTrack?
    let privacy: StoryPrivacy
}

// MARK: - Focus Indicator
struct FocusIndicator: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white, lineWidth: 2)
                .frame(width: 80, height: 80)
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .opacity(isAnimating ? 0 : 1.0)
            
            Circle()
                .stroke(Color.white, lineWidth: 1)
                .frame(width: 40, height: 40)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
struct CreateStoryView_Previews: PreviewProvider {
    static var previews: some View {
        CreateStoryView()
            .environmentObject(ThemeManager.shared)
    }
}
#endif