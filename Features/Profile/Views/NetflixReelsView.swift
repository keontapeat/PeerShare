import SwiftUI
import AVKit

struct NetflixReelsView: View {
    @State private var videoURLs: [URL] = [
        URL(fileURLWithPath: "/Users/keonta/Downloads/AQO31ODAtSlKoDMv8pQDtw8T4d7Mgveo4h9qI-buQj4rGhHMMqxl0VYtzEfOXOnPRCsYaEoFN22Rgs6cHooXpCslfo2cIjHZazIssfQ.mp4"),
        URL(fileURLWithPath: "/Volumes/14TB/Video Files/Scatz/Sequence 01_2.mp4"),
        URL(fileURLWithPath: "/Volumes/14TB/Video Files/Scatz - Zaza/Sequence 01.mp4")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("")
                .font(.title2)
                .bold()
                .foregroundColor(.black)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(videoURLs, id: \ .self) { url in
                        NetflixReelThumbnail(videoURL: url)
                    }
                }
                .padding(.horizontal)
                .scrollTargetBehavior(.paging)
            }
        }
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .padding()
    }
}

struct NetflixReelThumbnail: View {
    let videoURL: URL
    @State private var isPlaying = false
    @State private var player: AVPlayer
    @State private var thumbnail: UIImage?
    
    init(videoURL: URL) {
        self.videoURL = videoURL
        self.player = AVPlayer(url: videoURL)
    }
    
    var body: some View {
        ZStack(alignment: .center) {
            if let thumbnail = thumbnail, !isPlaying {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 220, height: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 5)
            }
            
            VideoPlayer(player: player)
                .scaledToFill()
                .frame(width: 220, height: 320)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 5)
                .opacity(isPlaying ? 1 : 0)
                .onDisappear {
                    player.pause()
                    player.seek(to: .zero)
                }
                
            if !isPlaying {
                Image(systemName: "play.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 55, height: 55)
                    .foregroundColor(.white.opacity(0.9))
                    .transition(.scale)
                    .onTapGesture {
                        isPlaying.toggle()
                        player.play()
                    }
            }
        }
        .frame(width: 220, height: 320)
        .onAppear {
            generateThumbnail()
        }
        .animation(.easeInOut(duration: 0.3), value: isPlaying)
    }
    
    private func generateThumbnail() {
        let asset = AVAsset(url: videoURL)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        let time = CMTime(seconds: 1, preferredTimescale: 600)
        
        DispatchQueue.global(qos: .background).async {
            if let cgImage = try? imageGenerator.copyCGImage(at: time, actualTime: nil) {
                let uiImage = UIImage(cgImage: cgImage)
                DispatchQueue.main.async {
                    self.thumbnail = uiImage
                }
            }
        }
    }
}

struct NetflixReelsView_Previews: PreviewProvider {
    static var previews: some View {
        NetflixReelsView()
            .preferredColorScheme(.light)
    }
}
