//
//  AudioRecorder.swift
//  VoiceKeyboardApp
//
//  Created by Алам Мамедов on 17.10.25.
//

import Foundation
import AVFoundation

class AudioRecorder: NSObject, AVAudioRecorderDelegate {
    private var recorder: AVAudioRecorder?
    private(set) var lastFileURL: URL?

    func startRecording() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .default)
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let tmpDir = FileManager.default.temporaryDirectory
        let filename = "voiceKeyboard_\(UUID().uuidString).m4a"
        let fileURL = tmpDir.appendingPathComponent(filename)
        self.lastFileURL = fileURL

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        recorder = try AVAudioRecorder(url: fileURL, settings: settings)
        recorder?.delegate = self
        recorder?.isMeteringEnabled = true
        recorder?.record()
    }

    func stopRecording() {
        recorder?.stop()
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            
        }
        recorder = nil
    }

    func cancelAndDelete() {
        recorder?.stop()
        if let url = lastFileURL {
            try? FileManager.default.removeItem(at: url)
        }
        recorder = nil
        lastFileURL = nil
    }
}
