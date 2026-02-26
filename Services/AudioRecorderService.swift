//
//  AudioRecorderService.swift
//  SLPNoteApp
//
//  Handles audio recording for therapy sessions
//

import Foundation
import AVFoundation
import Combine

class AudioRecorderService: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var isPaused = false
    @Published var recordingDuration: TimeInterval = 0
    @Published var audioLevel: Float = 0.0

    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private var meteringTimer: Timer?
    private var currentRecordingURL: URL?

    // MARK: - Recording Controls
    func startRecording() throws -> URL {
        // Request microphone permission
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try audioSession.setActive(true)

        // Create unique file URL
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "session_\(UUID().uuidString).m4a"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        currentRecordingURL = fileURL

        // Configure recording settings
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        // Initialize and start recorder
        audioRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
        audioRecorder?.delegate = self
        audioRecorder?.isMeteringEnabled = true
        audioRecorder?.prepareToRecord()

        guard let recorder = audioRecorder, recorder.record() else {
            throw AudioRecordingError.recordingFailed
        }

        isRecording = true
        isPaused = false
        recordingDuration = 0

        // Start timers
        startTimers()

        return fileURL
    }

    func pauseRecording() {
        audioRecorder?.pause()
        isPaused = true
        stopTimers()
    }

    func resumeRecording() {
        audioRecorder?.record()
        isPaused = false
        startTimers()
    }

    func stopRecording() -> URL? {
        audioRecorder?.stop()
        isRecording = false
        isPaused = false
        stopTimers()

        // Deactivate audio session
        try? AVAudioSession.sharedInstance().setActive(false)

        let url = currentRecordingURL
        currentRecordingURL = nil
        return url
    }

    func cancelRecording() {
        audioRecorder?.stop()
        isRecording = false
        isPaused = false
        stopTimers()

        // Delete the recording file
        if let url = currentRecordingURL {
            try? FileManager.default.removeItem(at: url)
            currentRecordingURL = nil
        }

        try? AVAudioSession.sharedInstance().setActive(false)
    }

    // MARK: - Timer Management
    private func startTimers() {
        // Duration timer (updates every second)
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let recorder = self.audioRecorder else { return }
            self.recordingDuration = recorder.currentTime
        }

        // Metering timer (updates audio level visualization)
        meteringTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let recorder = self.audioRecorder else { return }
            recorder.updateMeters()
            let averagePower = recorder.averagePower(forChannel: 0)
            // Convert dB to 0-1 scale
            let normalizedLevel = self.normalizedPowerLevel(fromDecibels: averagePower)
            self.audioLevel = normalizedLevel
        }
    }

    private func stopTimers() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        meteringTimer?.invalidate()
        meteringTimer = nil
        audioLevel = 0.0
    }

    private func normalizedPowerLevel(fromDecibels decibels: Float) -> Float {
        // dB range is typically -160 (silence) to 0 (max)
        // Normalize to 0.0 - 1.0 range
        let minDb: Float = -80.0
        let maxDb: Float = 0.0

        let clampedDb = max(minDb, min(maxDb, decibels))
        let normalized = (clampedDb - minDb) / (maxDb - minDb)
        return normalized
    }

    // MARK: - Utility
    func formattedDuration() -> String {
        let minutes = Int(recordingDuration) / 60
        let seconds = Int(recordingDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func deleteRecording(at url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}

// MARK: - AVAudioRecorderDelegate
extension AudioRecorderService: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            print("Recording finished unsuccessfully")
            cancelRecording()
        }
    }

    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            print("Recording encode error: \(error.localizedDescription)")
        }
        cancelRecording()
    }
}

// MARK: - Error Handling
enum AudioRecordingError: LocalizedError {
    case recordingFailed
    case permissionDenied

    var errorDescription: String? {
        switch self {
        case .recordingFailed:
            return "Failed to start audio recording."
        case .permissionDenied:
            return "Microphone access denied. Please enable in Settings."
        }
    }
}
