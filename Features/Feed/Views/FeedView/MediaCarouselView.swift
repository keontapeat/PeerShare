// Required imports
import SwiftUI
import AVKit

struct MediaCarouselView: View {
    let mediaItems: [MediaItem]
    
    var body: some View {
        TabView {
            ForEach(mediaItems) { item in
                if let image = item.image {
                    AsyncImage(url: URL(string: image)) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(maxHeight: 300)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        case .failure:
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else if let videoURL = item.videoURL, let url = URL(string: videoURL) {
                    FeedPostVideoPlayer(videoURL: url, isPlaying: .constant(false))
                }
            }
        }
        .tabViewStyle(PageTabViewStyle())
        .frame(height: 300)
    }
}

#if DEBUG
struct MediaCarouselView_Previews: PreviewProvider {
    static var previews: some View {
        MediaCarouselView(mediaItems: [
            MediaItem(image: "test_image"),
            MediaItem(videoURL: "test_video.mp4")
        ])
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
#endif

// End of file. No additional code.//
//  MediaCarouselView.swift
//  PeerShare
//
//  Created by Keonta  on 2/21/25.
//

