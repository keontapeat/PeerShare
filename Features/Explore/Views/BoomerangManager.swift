import AVFoundation
import UIKit
import Photos

@MainActor
class BoomerangManager: NSObject, ObservableObject {
    private var captureSession: AVCaptureSession?
    private var videoOutput: AVCaptureVideoDataOutput?
    private var capturedFrames: [UIImage] = []
    private var isCapturing = false
    
    @Published var captureProgress: Double = 0.0
    
    private let maxFrames = 30 // Capture 30 frames for smooth boomerang
    private var frameCount = 0
    
    func startCapture() async {
        guard !isCapturing else { return }
        
        isCapturing = true
        capturedFrames.removeAll()
        frameCount = 0
        captureProgress = 0.0
        
        // Start capturing frames
        await captureFrames()
    }
    
    func finishCapture() async -> URL? {
        guard isCapturing else { return nil }
        
        isCapturing = false
        
        // Create boomerang video from captured frames
        return await createBoomerangVideo()
    }
    
    private func captureFrames() async {
        // Simulate frame capture for demo
        // In a real implementation, this would capture actual video frames
        
        let frameInterval = 3.0 / Double(maxFrames) // 3 seconds total
        
        for i in 0..<maxFrames {
            guard isCapturing else { break }
            
            // Simulate frame capture
            try? await Task.sleep(nanoseconds: UInt64(frameInterval * 1_000_000_000))
            
            frameCount += 1
            captureProgress = Double(frameCount) / Double(maxFrames)
            
            // In a real implementation, you would capture actual frames here
            // For demo purposes, we'll create placeholder frames
            if let placeholderFrame = createPlaceholderFrame() {
                capturedFrames.append(placeholderFrame)
            }
        }
    }
    
    private func createPlaceholderFrame() -> UIImage? {
        let size = CGSize(width: 1080, height: 1920)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // Create a gradient background
            let colors = [UIColor.blue.cgColor, UIColor.purple.cgColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: nil)!
            
            context.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
            
            // Add some text
            let text = "Frame \(frameCount)"
            let font = UIFont.systemFont(ofSize: 48, weight: .bold)
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor.white
            ]
            
            let textSize = text.size(withAttributes: attributes)
            let textRect = CGRect(
                x: (size.width - textSize.width) / 2,
                y: (size.height - textSize.height) / 2,
                width: textSize.width,
                height: textSize.height
            )
            
            text.draw(in: textRect, withAttributes: attributes)
        }
    }
    
    private func createBoomerangVideo() async -> URL? {
        guard !capturedFrames.isEmpty else { return nil }
        
        // Create forward and backward sequence
        let forwardFrames = capturedFrames
        let backwardFrames = Array(capturedFrames.reversed())
        let allFrames = forwardFrames + backwardFrames
        
        // Create video from frames
        let outputURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("boomerang_\(UUID().uuidString).mp4")
        
        return await withCheckedContinuation { continuation in
            createVideoFromImages(allFrames, outputURL: outputURL) { success in
                continuation.resume(returning: success ? outputURL : nil)
            }
        }
    }
    
    private func createVideoFromImages(_ images: [UIImage], outputURL: URL, completion: @escaping (Bool) -> Void) {
        // Remove existing file
        try? FileManager.default.removeItem(at: outputURL)
        
        guard let firstImage = images.first else {
            completion(false)
            return
        }
        
        let videoWriter = try? AVAssetWriter(outputURL: outputURL, fileType: .mp4)
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: firstImage.size.width,
            AVVideoHeightKey: firstImage.size.height
        ]
        
        let videoWriterInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        videoWriterInput.expectsMediaDataInRealTime = true
        
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: videoWriterInput,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
                kCVPixelBufferWidthKey as String: firstImage.size.width,
                kCVPixelBufferHeightKey as String: firstImage.size.height
            ]
        )
        
        guard let writer = videoWriter else {
            completion(false)
            return
        }
        
        writer.add(videoWriterInput)
        writer.startWriting()
        writer.startSession(atSourceTime: .zero)
        
        let frameTime = CMTime(value: 1, timescale: 15) // 15 FPS
        var frameIndex = 0
        
        videoWriterInput.requestMediaDataWhenReady(on: DispatchQueue.main) {
            while videoWriterInput.isReadyForMoreMediaData && frameIndex < images.count {
                let image = images[frameIndex]
                let pixelBuffer = self.pixelBuffer(from: image)
                
                if let buffer = pixelBuffer {
                    let presentationTime = CMTimeMultiply(frameTime, multiplier: Int32(frameIndex))
                    adaptor.append(buffer, withPresentationTime: presentationTime)
                }
                
                frameIndex += 1
            }
            
            if frameIndex >= images.count {
                videoWriterInput.markAsFinished()
                writer.finishWriting {
                    completion(writer.status == .completed)
                }
            }
        }
    }
    
    private func pixelBuffer(from image: UIImage) -> CVPixelBuffer? {
        let attrs = [
            kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue,
            kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue
        ] as CFDictionary
        
        var pixelBuffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(
            kCFAllocatorDefault,
            Int(image.size.width),
            Int(image.size.height),
            kCVPixelFormatType_32ARGB,
            attrs,
            &pixelBuffer
        )
        
        guard status == kCVReturnSuccess, let buffer = pixelBuffer else {
            return nil
        }
        
        CVPixelBufferLockBaseAddress(buffer, CVPixelBufferLockFlags(rawValue: 0))
        
        let pixelData = CVPixelBufferGetBaseAddress(buffer)
        let rgbColorSpace = CGColorSpaceCreateDeviceRGB()
        
        let context = CGContext(
            data: pixelData,
            width: Int(image.size.width),
            height: Int(image.size.height),
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: rgbColorSpace,
            bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
        )
        
        context?.translateBy(x: 0, y: image.size.height)
        context?.scaleBy(x: 1.0, y: -1.0)
        
        UIGraphicsPushContext(context!)
        image.draw(in: CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height))
        UIGraphicsPopContext()
        
        CVPixelBufferUnlockBaseAddress(buffer, CVPixelBufferLockFlags(rawValue: 0))
        
        return buffer
    }
}