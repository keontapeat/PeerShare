import AVFoundation
import UIKit
import Vision

@MainActor
class CameraManager: NSObject, ObservableObject {
    let session = AVCaptureSession()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var photoOutput = AVCapturePhotoOutput()
    private var movieOutput = AVCaptureMovieFileOutput()
    
    private var currentVideoInput: AVCaptureDeviceInput?
    private var currentAudioInput: AVCaptureDeviceInput?
    
    @Published var isSessionRunning = false
    @Published var flashMode: AVCaptureDevice.FlashMode = .off
    @Published var cameraPosition: AVCaptureDevice.Position = .back
    
    private var photoCompletion: ((UIImage?) -> Void)?
    private var videoCompletion: ((URL?) -> Void)?
    
    override init() {
        super.init()
        // Setup will be called explicitly from the view
    }
    
    private func setupSessionAsync() async {
        await setupSession()
    }
    
    func setupSession() async {
        guard await requestCameraPermission() else { return }
        guard await requestMicrophonePermission() else { return }
        
        session.sessionPreset = .photo
        
        // Add video input
        await addVideoInput()
        
        // Add audio input
        await addAudioInput()
        
        // Add outputs
        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
        }
        
        if session.canAddOutput(movieOutput) {
            session.addOutput(movieOutput)
        }
        
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
            videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
        }
    }
    
    func startSession() async {
        guard !isSessionRunning else { return }
        
        Task {
            session.startRunning()
            isSessionRunning = session.isRunning
        }
    }
    
    func stopSession() {
        guard isSessionRunning else { return }
        
        session.stopRunning()
        isSessionRunning = false
    }
    
    func capturePhoto() async -> UIImage? {
        return await withCheckedContinuation { continuation in
            photoCompletion = { image in
                continuation.resume(returning: image)
            }
            
            let settings = AVCapturePhotoSettings()
            settings.flashMode = flashMode
            
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
    
    func startVideoRecording() async {
        guard !movieOutput.isRecording else { return }
        
        let tempURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("temp_video.mov")
        
        // Remove existing file if it exists
        try? FileManager.default.removeItem(at: tempURL)
        
        movieOutput.startRecording(to: tempURL, recordingDelegate: self)
    }
    
    func stopVideoRecording() async -> URL? {
        guard movieOutput.isRecording else { return nil }
        
        return await withCheckedContinuation { continuation in
            videoCompletion = { url in
                continuation.resume(returning: url)
            }
            
            movieOutput.stopRecording()
        }
    }
    
    func flipCamera() async {
        cameraPosition = cameraPosition == .back ? .front : .back
        await addVideoInput()
    }
    
    func setFlashMode(_ mode: AVCaptureDevice.FlashMode) {
        flashMode = mode
    }
    
    func focus(at point: CGPoint) async {
        guard let device = currentVideoInput?.device else { return }
        
        do {
            try device.lockForConfiguration()
            
            if device.isFocusModeSupported(.autoFocus) {
                device.focusMode = .autoFocus
                device.focusPointOfInterest = point
            }
            
            if device.isExposureModeSupported(.autoExpose) {
                device.exposureMode = .autoExpose
                device.exposurePointOfInterest = point
            }
            
            device.unlockForConfiguration()
        } catch {
            print("Error focusing camera: \(error)")
        }
    }
    
    private func addVideoInput() async {
        // Remove existing input
        if let currentInput = currentVideoInput {
            session.removeInput(currentInput)
        }
        
        // Add new input
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: cameraPosition),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        
        if session.canAddInput(input) {
            session.addInput(input)
            currentVideoInput = input
        }
    }
    
    private func addAudioInput() async {
        guard let device = AVCaptureDevice.default(for: .audio),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        
        if session.canAddInput(input) {
            session.addInput(input)
            currentAudioInput = input
        }
    }
    
    private func requestCameraPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }
    
    private func requestMicrophonePermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .audio)
        default:
            return false
        }
    }
}

// MARK: - Delegate Methods
extension CameraManager: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        Task { @MainActor in
            guard error == nil,
                  let imageData = photo.fileDataRepresentation(),
                  let image = UIImage(data: imageData) else {
                photoCompletion?(nil)
                return
            }
            
            photoCompletion?(image)
        }
    }
}

extension CameraManager: AVCaptureFileOutputRecordingDelegate {
    nonisolated func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        Task { @MainActor in
            if error == nil {
                videoCompletion?(outputFileURL)
            } else {
                videoCompletion?(nil)
            }
        }
    }
}

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // Handle real-time video processing here
        // This can be used for AR effects, face detection, etc.
    }
}