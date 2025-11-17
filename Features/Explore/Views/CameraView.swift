import SwiftUI
import AVFoundation

struct CameraView: View {
    @Binding var videoURL: URL?
    @StateObject private var cameraModel = CameraModel()
    
    var body: some View {
        ZStack {
            CameraPreview(session: cameraModel.session)
                .ignoresSafeArea()
            VStack {
                Spacer()
                HStack {
                    Button(action: { cameraModel.switchCamera() }) {
                        Image(systemName: "arrow.triangle.2.circlepath.camera")
                            .font(.title)
                            .padding()
                            .background(Color.white.opacity(0.8))
                            .clipShape(Circle())
                    }
                    Spacer()
                    Button(action: { cameraModel.recording ? cameraModel.stopRecording() : cameraModel.startRecording() }) {
                        Image(systemName: cameraModel.recording ? "stop.fill" : "video.fill")
                            .font(.title)
                            .padding(20)
                            .background(Color.red)
                            .clipShape(Circle())
                            .foregroundColor(.white)
                    }
                }
                .padding()
            }
            .padding()
        }
        .onAppear {
            cameraModel.configure()
        }
    }
}

final class CameraModel: ObservableObject {
    let session = AVCaptureSession()
    @Published var recording = false
    
    func configure() {
        // Setup camera input and output
        session.beginConfiguration()
        // Add the necessary camera configuration code here
        session.commitConfiguration()
    }
    
    func switchCamera() {
        // Implement camera switching logic
    }
    
    func startRecording() {
        // Implement recording start logic
        recording = true
    }
    
    func stopRecording() {
        // Implement recording stop logic
        recording = false
    }
}

// Preview for CameraView
struct CameraView_Previews: PreviewProvider {
    @State static var videoURL: URL? = nil

    static var previews: some View {
        CameraView(videoURL: $videoURL)
    }
}
