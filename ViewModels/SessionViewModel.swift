//
//  SessionViewModel.swift
//  SLPNoteApp
//
//  ViewModel for session recording and management
//

import Foundation
import AVFoundation
import Combine

enum SessionTab {
    case liveRecord
    case postSession
}

class SessionViewModel: ObservableObject {
    @Published var currentTab: SessionTab = .liveRecord
    @Published var selectedNoteFormat: NoteFormat = .soap
    @Published var isRecording = false
    @Published var isPaused = false
    @Published var recordingDuration: TimeInterval = 0
    @Published var transcript = ""
    @Published var audioLevel: Float = 0.0
    @Published var errorMessage: String?
    @Published var showingNoteReview = false

    private let audioRecorder = AudioRecorderService()
    private let speechRecognizer = SpeechRecognitionService()
    private let persistence: PersistenceController

    private var session: Session
    private var audioFileURL: URL?
    private var cancellables = Set<AnyCancellable>()

    init(session: Session, persistence: PersistenceController = .shared) {
        self.session = session
        self.persistence = persistence
        self.selectedNoteFormat = session.noteFormatEnum

        setupBindings()
    }

    private func setupBindings() {
        // Bind audio recorder state to view model
        audioRecorder.$isRecording
            .assign(to: &$isRecording)

        audioRecorder.$isPaused
            .assign(to: &$isPaused)

        audioRecorder.$recordingDuration
            .assign(to: &$recordingDuration)

        audioRecorder.$audioLevel
            .assign(to: &$audioLevel)

        // Bind speech recognizer transcript
        speechRecognizer.$transcript
            .assign(to: &$transcript)
    }

    // MARK: - Recording Controls
    func startRecording() {
        Task {
            // Request speech recognition authorization if needed
            if speechRecognizer.authorizationStatus != .authorized {
                let authorized = await speechRecognizer.requestAuthorization()
                if !authorized {
                    await MainActor.run {
                        errorMessage = "Speech recognition not authorized"
                    }
                    return
                }
            }

            // Start audio recording
            do {
                let url = try audioRecorder.startRecording()
                audioFileURL = url

                // Start live transcription
                try speechRecognizer.startLiveTranscription()
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to start recording: \(error.localizedDescription)"
                }
            }
        }
    }

    func pauseRecording() {
        audioRecorder.pauseRecording()
        speechRecognizer.stopLiveTranscription()
    }

    func resumeRecording() {
        audioRecorder.resumeRecording()
        do {
            try speechRecognizer.startLiveTranscription()
        } catch {
            errorMessage = "Failed to resume transcription: \(error.localizedDescription)"
        }
    }

    func stopRecording() {
        if let url = audioRecorder.stopRecording() {
            audioFileURL = url
        }
        speechRecognizer.stopLiveTranscription()

        // Update session
        session.rawTranscript = transcript
        session.durationSeconds = Int32(recordingDuration)
        session.audioFileURL = audioFileURL?.path
        session.noteFormat = selectedNoteFormat.rawValue
        persistence.save()
    }

    func cancelRecording() {
        audioRecorder.cancelRecording()
        speechRecognizer.reset()
        transcript = ""
        audioFileURL = nil
    }

    // MARK: - Post-Session Mode
    func importAudioFile(url: URL) {
        audioFileURL = url

        Task {
            do {
                let transcribedText = try await speechRecognizer.transcribeAudioFile(url: url)
                await MainActor.run {
                    transcript = transcribedText
                    session.rawTranscript = transcribedText
                    session.audioFileURL = url.path
                    persistence.save()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to transcribe audio: \(error.localizedDescription)"
                }
            }
        }
    }

    func updateTranscript(_ text: String) {
        transcript = text
        session.rawTranscript = text
        persistence.save()
    }

    // MARK: - Note Generation
    func generateNote() {
        guard !transcript.isEmpty else {
            errorMessage = "Cannot generate note from empty transcript"
            return
        }

        let patientName = session.patient?.name ?? ""
        let generatedNote = NoteGeneratorService.shared.generateNote(
            from: transcript,
            format: selectedNoteFormat,
            patientName: patientName
        )

        session.generatedNote = generatedNote.fullNote
        session.noteFormat = selectedNoteFormat.rawValue
        persistence.save()

        showingNoteReview = true
    }

    // MARK: - Computed Properties
    var formattedDuration: String {
        let minutes = Int(recordingDuration) / 60
        let seconds = Int(recordingDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
