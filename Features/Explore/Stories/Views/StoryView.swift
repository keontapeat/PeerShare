import SwiftUI
import AVKit

struct StoryView: View {
    let story: Story
    @State private var showProfilePic = true
    @State private var player: AVPlayer?
    @State private var bounceScale: CGFloat = 1.0

    var body: some View {
        VStack {
            ZStack {
                Circle()
                    .stroke(LinearGradient(
                        colors: [.purple, .blue, .pink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ), lineWidth: 3)
                    .frame(width: 80, height: 80)
                    .scaleEffect(bounceScale)

                ZStack {
                    if showProfilePic {
                        Image(story.authorImageName)
                            .resizable()
                            .frame(width: 74, height: 74)
                            .clipShape(Circle())
                            .transition(.opacity)
                            .opacity(showProfilePic ? 1 : 0)
                    } else {
                        mediaView
                            .frame(width: 74, height: 74)
                            .clipShape(Circle())
                            .transition(.opacity)
                            .opacity(showProfilePic ? 0 : 1)
                    }
                }
                .animation(.easeInOut(duration: 0.5), value: showProfilePic)
                .scaleEffect(bounceScale)
            }
            .onAppear {
                startBouncing()
                toggleWithDelay()
            }
            
            Text(story.username)
                .font(.caption)
                .foregroundColor(.primary)
                .lineLimit(1)
            
        }
        .frame(width: 80) // Ensures all story views are uniform in width
    }

    /// Starts the bounce animation loop
    private func startBouncing() {
        Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.6)) {
                bounceScale = bounceScale == 1.0 ? 1.1 : 1.0
            }
        }
    }

    /// Toggles between profile pic and preview while keeping the animation in sync
    private func toggleWithDelay() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            withAnimation(.easeInOut(duration: 0.5)) {
                showProfilePic.toggle()
            }
            toggleWithDelay()
        }
    }

    @ViewBuilder
    private var mediaView: some View {
        switch story.media {
        case .image(let imageName):
            Image(imageName)
                .resizable()
                .scaledToFill()
        case .video(let videoURL):
            VideoPlayer(player: player ?? AVPlayer(url: videoURL))
                .scaledToFill()
                .onAppear {
                    if player == nil {
                        player = AVPlayer(url: videoURL)
                    }
                    player?.play()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        player?.pause()
                    }
                }
                .onDisappear {
                    player?.pause()
                }
        }
    }
}

struct myStoriesView: View {
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 8) { // Ensures uniform spacing between stories
                ForEach(Story.sampleStories) { story in
                    StoryView(story: story)
                }
            }
            .padding(.horizontal, 8) // Prevents stories from touching the screen edge
        }
    }
}

struct MyStoryView_Previews: PreviewProvider {
    static var previews: some View {
        myStoriesView()
            .padding()
    }
}

