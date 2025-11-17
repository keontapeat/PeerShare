import SwiftUI

struct StoryDetailView: View {
    let story: Story
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showingControls = true
    @State private var progress: CGFloat = 0.0
    @State private var timer: Timer?
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    @State private var showingExitAnimation = false
    @State private var exitDirection: ExitDirection = .none
    
    private enum ExitDirection {
        case none, swipeDown, swipeUp, swipeLeft, swipeRight
    }
    
    var body: some View {
        ZStack {
            // Background gradient overlay
            LinearGradient(
                colors: [Color.black.opacity(0.9), Color.black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Background media content
            mediaContent
                .ignoresSafeArea()
                .scaleEffect(isDragging ? 0.95 : 1.0)
                .offset(y: dragOffset.height * 0.5)
                .opacity(isDragging ? 0.8 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isDragging)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showingControls.toggle()
                    }
                    
                    // Haptic feedback
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                }
            
            // Exit visual feedback overlay
            if isDragging && dragOffset.height > 50 {
                VStack {
                    Spacer()
                    
                    VStack(spacing: 12) {
                        Image(systemName: "chevron.down.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                            .opacity(0.8)
                        
                        Text("Release to close")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .opacity(0.8)
                    }
                    .padding()
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                    
                    Spacer()
                }
                .transition(.opacity.combined(with: .scale))
            }
            
            // Story Progress Bar
            VStack {
                HStack {
                    ProgressView(value: progress, total: 1.0)
                        .progressViewStyle(LinearProgressViewStyle(tint: .white))
                        .frame(height: 3)
                        .background(Color.white.opacity(0.3))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                
                Spacer()
            }
            .opacity(showingControls ? 1 : 0)
            .animation(.easeInOut(duration: 0.3), value: showingControls)
            
            // Top Controls with enhanced styling
            VStack {
                HStack {
                    // Enhanced Back Button
                    Button(action: {
                        exitWithAnimation(.swipeLeft)
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.black.opacity(0.7))
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                            
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(showingControls ? 1.0 : 0.8)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showingControls)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    
                    Spacer()
                    
                    // Enhanced Story Author Info
                    HStack(spacing: 12) {
                        Image(story.authorImageName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 42, height: 42)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.white, .white.opacity(0.7)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ), 
                                        lineWidth: 2
                                    )
                            )
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text(story.username)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                            
                            Text("2h ago")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                                .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                        }
                    }
                    
                    Spacer()
                    
                    // Enhanced Close Button
                    Button(action: {
                        exitWithAnimation(.swipeUp)
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.black.opacity(0.7))
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                            
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(showingControls ? 1.0 : 0.8)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showingControls)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 80)
                
                Spacer()
            }
            .opacity(showingControls ? 1 : 0)
            .animation(.easeInOut(duration: 0.3), value: showingControls)
            
            // Enhanced Bottom Controls
            VStack {
                Spacer()
                
                HStack {
                    // Enhanced Reply Button
                    Button(action: {
                        // Reply to story
                        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                        impactFeedback.impactOccurred()
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: "message.fill")
                                .font(.system(size: 16, weight: .medium))
                            Text("Send message")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.7))
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                        )
                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    
                    Spacer()
                    
                    // Enhanced Action Buttons
                    HStack(spacing: 16) {
                        // Like Button
                        Button(action: {
                            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                            impactFeedback.impactOccurred()
                        }) {
                            ZStack {
                                Circle()
                                    .fill(Color.black.opacity(0.7))
                                    .frame(width: 52, height: 52)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                    )
                                
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        }
                        .buttonStyle(ScaleButtonStyle())
                        
                        // Share Button
                        Button(action: {
                            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                            impactFeedback.impactOccurred()
                        }) {
                            ZStack {
                                Circle()
                                    .fill(Color.black.opacity(0.7))
                                    .frame(width: 52, height: 52)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                    )
                                
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 50)
            }
            .opacity(showingControls ? 1 : 0)
            .animation(.easeInOut(duration: 0.3), value: showingControls)
            
            // Navigation Areas (left/right tap for story navigation)
            HStack(spacing: 0) {
                // Previous story area
                Rectangle()
                    .fill(Color.clear)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onTapGesture {
                        exitWithAnimation(.swipeRight)
                    }
                
                // Next story area
                Rectangle()
                    .fill(Color.clear)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onTapGesture {
                        exitWithAnimation(.swipeLeft)
                    }
            }
        }
        .background(Color.black)
        .navigationBarHidden(true)
        .statusBarHidden(true)
        .onAppear {
            startProgressTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation
                    isDragging = true
                    
                    // Hide controls while dragging
                    if showingControls {
                        withAnimation(.easeOut(duration: 0.2)) {
                            showingControls = false
                        }
                    }
                }
                .onEnded { value in
                    isDragging = false
                    
                    // Determine exit based on gesture
                    if value.translation.height > 120 {
                        exitWithAnimation(.swipeDown)
                    } else if value.translation.height < -120 {
                        exitWithAnimation(.swipeUp)
                    } else if value.translation.width > 120 {
                        exitWithAnimation(.swipeRight)
                    } else if value.translation.width < -120 {
                        exitWithAnimation(.swipeLeft)
                    } else {
                        // Snap back to original position
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            dragOffset = .zero
                            showingControls = true
                        }
                    }
                }
        )
        .scaleEffect(showingExitAnimation ? 0.8 : 1.0)
        .opacity(showingExitAnimation ? 0 : 1.0)
    }
    
    @ViewBuilder
    private var mediaContent: some View {
        GeometryReader { geometry in
            switch story.media {
            case .image(let imageName):
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .overlay(
                        // Subtle gradient overlay for better text readability
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.3),
                                Color.clear,
                                Color.clear,
                                Color.black.opacity(0.3)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            case .video:
                Rectangle()
                    .fill(Color.black)
                    .overlay(
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 100, height: 100)
                                
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            
                            Text("Video Story")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                    )
            }
        }
    }
    
    private func startProgressTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            withAnimation(.linear(duration: 0.1)) {
                progress += 0.01
                if progress >= 1.0 {
                    exitWithAnimation(.none)
                }
            }
        }
    }
    
    private func exitWithAnimation(_ direction: ExitDirection) {
        exitDirection = direction
        
        // Haptic feedback based on exit method
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Different exit animations based on direction
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            showingExitAnimation = true
            
            switch direction {
            case .swipeDown:
                dragOffset = CGSize(width: 0, height: 500)
            case .swipeUp:
                dragOffset = CGSize(width: 0, height: -500)
            case .swipeLeft:
                dragOffset = CGSize(width: -500, height: 0)
            case .swipeRight:
                dragOffset = CGSize(width: 500, height: 0)
            case .none:
                break
            }
        }
        
        // Dismiss after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dismiss()
        }
    }
}

// MARK: - Custom Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Preview
#if DEBUG
struct StoryDetailView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            StoryDetailView(story: Story(
                media: .image("friend_post"),
                username: "scatzripky6",
                authorImageName: "friend_profile"
            ))
            .environmentObject(ThemeManager.shared)
            .previewDisplayName("Light Mode")
            
            StoryDetailView(story: Story(
                media: .image("friend_post"),
                username: "scatzripky6",
                authorImageName: "friend_profile"
            ))
            .environmentObject(ThemeManager.shared)
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark Mode")
        }
    }
}
#endif