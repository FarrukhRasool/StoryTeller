//
//  InMemoryWavRecorder.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//
import SwiftUI
import AVFoundation

class InMemoryWavRecorder: ObservableObject {
    private let audioEngine = AVAudioEngine()
    private var inputNode: AVAudioInputNode?
    private var audioFormat: AVAudioFormat?
    
    private var bufferData = Data()
    @Published private(set) var isRecording = false
    
    var onFinishRecording: ((Data) -> Void)?

    func startRecording() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try audioSession.setActive(true)

        inputNode = audioEngine.inputNode
        guard let inputNode else { return }

        self.audioFormat = inputNode.inputFormat(forBus: 0)
        self.bufferData = Data()
        self.isRecording = true
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: self.audioFormat)
        { [weak self] buffer, _ in
            guard let self = self else { return }
            let pcmBuffer = buffer.audioBufferList.pointee.mBuffers
            if let mData = pcmBuffer.mData {
                let pcmData = Data(bytes: mData, count: Int(pcmBuffer.mDataByteSize))
                self.bufferData.append(pcmData)
            }
        }
        
        try audioEngine.start()
    }

    
    func stopRecording(onSuccessClosure: @escaping (String)->()) {
        guard isRecording else { return }
        
        audioEngine.stop()
        inputNode?.removeTap(onBus: 0)
        
        guard let format = audioFormat else { return }
        let wavData = buildWavFile(pcmData: bufferData, format: format)
        DispatchQueue.main.async {
            self.isRecording = false
            Streaming.generateResponseAudio(wavData: wavData) { result in
                switch result {
                case .success(let response):
                    print("Success: \(response)")
                    onSuccessClosure(response)
                case .failure(let error):
                    print("Error: \(error)")
                }
            }
        }
    }
    
    private func buildWavFile(pcmData: Data, format: AVAudioFormat) -> Data {
        let sampleRate = UInt32(format.sampleRate)
        let channels = UInt16(format.channelCount)
        let bitsPerSample: UInt16 = 16
        let byteRate = sampleRate * UInt32(channels) * UInt32(bitsPerSample / 8)
        let blockAlign = UInt16(channels * bitsPerSample / 8)
        
        var header = Data()
        
        header.append("RIFF".data(using: .ascii)!)
        header.append(UInt32(36 + pcmData.count).littleEndianData)
        header.append("WAVE".data(using: .ascii)!)
        header.append("fmt ".data(using: .ascii)!)
        header.append(UInt32(16).littleEndianData) // Subchunk1Size
        header.append(UInt16(1).littleEndianData) // AudioFormat = PCM
        header.append(channels.littleEndianData)
        header.append(sampleRate.littleEndianData)
        header.append(byteRate.littleEndianData)
        header.append(blockAlign.littleEndianData)
        header.append(bitsPerSample.littleEndianData)
        header.append("data".data(using: .ascii)!)
        header.append(UInt32(pcmData.count).littleEndianData)
        
        var wav = Data()
        wav.append(header)
        wav.append(pcmData)
        return wav
    }
    
    
}

private extension UInt16 {
    var littleEndianData: Data {
        withUnsafeBytes(of: self.littleEndian) { Data($0) }
    }
}

private extension UInt32 {
    var littleEndianData: Data {
        withUnsafeBytes(of: self.littleEndian) { Data($0) }
    }
}

