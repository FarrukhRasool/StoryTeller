//
//  InMemoryVideoRecorder.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//
import SwiftUI
import AVFoundation

class InMemoryVideoRecorder: NSObject, ObservableObject {
    @Published var isRecording = false
    private let captureSession = AVCaptureSession()
    private var videoOutput: AVCaptureMovieFileOutput?
    private var outputURL: URL?
    private var timer: Timer?
    var onFinishRecording: ((ProcessVideoAPIResponse) -> Void)?

    override init() {
        super.init()
        setupSession()
    }

    private func setupSession() {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .high

        // Add front camera input (no audio)
        if let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
           let videoInput = try? AVCaptureDeviceInput(device: videoDevice),
           captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        } else {
            print("❌ Cannot add front camera input")
            captureSession.commitConfiguration()
            return
        }

        // Add movie output
        let movieOutput = AVCaptureMovieFileOutput()
        if captureSession.canAddOutput(movieOutput) {
            captureSession.addOutput(movieOutput)
            self.videoOutput = movieOutput
        } else {
            print("❌ Cannot add movie file output")
            captureSession.commitConfiguration()
            return
        }

        captureSession.commitConfiguration()
        captureSession.startRunning()
    }

    func startRecording() {
        guard let videoOutput = videoOutput else {
            print("❌ Video output not configured")
            return
        }
        self.isRecording = true
        let tempFilename = UUID().uuidString + ".mp4"
        let outputPath = NSTemporaryDirectory().appending(tempFilename)
        let outputURL = URL(fileURLWithPath: outputPath)

        try? FileManager.default.removeItem(at: outputURL)
        self.outputURL = outputURL

        videoOutput.startRecording(to: outputURL, recordingDelegate: self)

        // Stop after 2 seconds
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false) { [weak self] _ in
            self?.stopRecording()
        }
    }

    func stopRecording() {
        videoOutput?.stopRecording()
        timer?.invalidate()
        timer = nil
    }
}

extension InMemoryVideoRecorder: AVCaptureFileOutputRecordingDelegate {
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL,
                    from connections: [AVCaptureConnection], error: Error?) {
        if let error = error {
            print("❌ Recording error: \(error.localizedDescription)")
            return
        }

        do {
            let videoData = try Data(contentsOf: outputFileURL)
            print("✅ Video recorded and converted to Data, \(videoData.count)")
            try FileManager.default.removeItem(at: outputFileURL) // Clean up
           
            DispatchQueue.main.async {
                Streaming.generateResponseVideo(mp4Data: videoData){ [weak self] result in
                    switch result {
                    case .success(let response):
                        self?.isRecording = false
                        print("Success: \(response)")
                        self?.onFinishRecording?(response)
                    case .failure(let error):
                        print("Error: \(error)")
                    }
                }
            }
        } catch {
            print("❌ Failed to convert video to Data: \(error)")
        }
    }
}



