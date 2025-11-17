// Remove duplicate FeedPostVideoPlayer declarations
import SwiftUI
import AVKit

struct FeedPostVideoPlayer: View {
    let videoURL: URL
    @Binding var isPlaying: Bool
    @State private var player: AVPlayer?
    
    var body: some View {
        VideoPlayer(player: player)
            .aspectRatio(16/9, contentMode: .fit)
            .cornerRadius(12)
            .onAppear {
                player = AVPlayer(url: videoURL)
                if isPlaying {
                    player?.play()
                }
            }
            .onDisappear {
                player?.pause()
            }
            .onChange(of: isPlaying) { oldValue, newValue in
                if newValue {
                    player?.play()
                } else {
                    player?.pause()
                }
            }
    }
}

#if DEBUG
struct FeedPostVideoPlayer_Previews: PreviewProvider {
    static var previews: some View {
        if let url = URL(string: "test_video.mp4") {
            FeedPostVideoPlayer(videoURL: url, isPlaying: .constant(true))
        }
    }
}
#endif

// End of file. No additional code.
