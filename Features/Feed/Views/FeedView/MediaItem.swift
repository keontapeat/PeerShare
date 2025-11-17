import Foundation

public struct MediaItem: Identifiable {
    public let id = UUID()
    public let image: String?
    public let videoURL: String?
    
    public init(image: String) {
        self.image = image
        self.videoURL = nil
    }
    
    public init(videoURL: String) {
        self.image = nil
        self.videoURL = videoURL
    }
}

#if DEBUG
import SwiftUI

struct MediaItem_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            Text("Image: \(MediaItem(image: "test.jpg").image ?? "none")")
            Text("Video: \(MediaItem(videoURL: "test.mp4").videoURL ?? "none")")
        }
    }
}
#endif

// End of file. No additional code.
