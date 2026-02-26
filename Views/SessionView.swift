//
//  SessionView.swift
//  SLPNoteApp
//
//  Core session recording and dictation view
//

import SwiftUI

struct SessionView: View {
    @StateObject private var viewModel: SessionViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showingNoteReview = false

    init(session: Session) {
        _viewModel = StateObject(wrappedValue: SessionViewModel(session: session))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Tab selector
            Picker("Mode", selection: $viewModel.currentTab) {
                Text("Live Record").tag(SessionTab.liveRecord)
                Text("Post-Session").tag(SessionTab.postSession)
            }
            .pickerStyle(.segmented)
            .padding()

            // Tab content
            TabView(selection: $viewModel.currentTab) {
                liveRecordTab
                    .tag(SessionTab.liveRecord)

                postSessionTab
                    .tag(SessionTab.postSession)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Note format selector
            Divider()

            HStack {
                Text("Note Format:")
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Picker("Format", selection: $viewModel.selectedNoteFormat) {
                    ForEach(NoteFormat.allCases, id: \.self) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                .pickerStyle(.menu)
            }
            .padding()
            .background(Color(.systemGray6))

            // Generate button
            Button {
                viewModel.generateNote()
            } label: {
                Label("Generate Notes", systemImage: "doc.text.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.transcript.isEmpty ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .disabled(viewModel.transcript.isEmpty)
            .padding()
        }
        .navigationTitle("Recording Session")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $viewModel.showingNoteReview) {
            if let session = viewModel.session {
                NoteReviewView(session: session)
            }
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }

    // MARK: - Live Record Tab
    private var liveRecordTab: View {
        VStack(spacing: 20) {
            // Waveform visualizer (simplified)
            WaveformView(audioLevel: viewModel.audioLevel)
                .frame(height: 100)
                .padding()

            // Recording controls
            HStack(spacing: 40) {
                if !viewModel.isRecording {
                    // Start button
                    Button {
                        viewModel.startRecording()
                    } label: {
                        VStack {
                            Image(systemName: "record.circle")
                                .font(.system(size: 60))
                                .foregroundColor(.red)
                            Text("Start")
                                .font(.caption)
                        }
                    }
                } else {
                    // Pause/Resume button
                    Button {
                        if viewModel.isPaused {
                            viewModel.resumeRecording()
                        } else {
                            viewModel.pauseRecording()
                        }
                    } label: {
                        VStack {
                            Image(systemName: viewModel.isPaused ? "play.circle" : "pause.circle")
                                .font(.system(size: 60))
                                .foregroundColor(.blue)
                            Text(viewModel.isPaused ? "Resume" : "Pause")
                                .font(.caption)
                        }
                    }

                    // Stop button
                    Button {
                        viewModel.stopRecording()
                    } label: {
                        VStack {
                            Image(systemName: "stop.circle")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("Stop")
                                .font(.caption)
                        }
                    }
                }
            }
            .padding()

            // Duration display
            Text(viewModel.formattedDuration)
                .font(.system(size: 48, weight: .light, design: .monospaced))
                .padding()

            // Real-time transcript
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Live Transcript")
                        .font(.headline)
                        .padding(.horizontal)

                    Text(viewModel.transcript.isEmpty ? "Transcript will appear here..." : viewModel.transcript)
                        .font(.body)
                        .foregroundColor(viewModel.transcript.isEmpty ? .gray : .primary)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
            }
            .frame(maxHeight: .infinity)
        }
        .padding(.top)
    }

    // MARK: - Post-Session Tab
    private var postSessionTab: View {
        VStack(spacing: 20) {
            // Import audio button
            Button {
                // File picker would go here
            } label: {
                Label("Import Audio File", systemImage: "arrow.down.doc")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
            }
            .padding()

            Text("- OR -")
                .font(.caption)
                .foregroundColor(.gray)

            // Manual transcript entry
            VStack(alignment: .leading, spacing: 8) {
                Text("Type or dictate your session notes:")
                    .font(.headline)

                TextEditor(text: $viewModel.transcript)
                    .font(.body)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .frame(minHeight: 200)
                    .onChange(of: viewModel.transcript) { newValue in
                        viewModel.updateTranscript(newValue)
                    }
            }
            .padding()

            Spacer()
        }
        .padding(.top)
    }
}

// MARK: - Waveform Visualizer
struct WaveformView: View {
    let audioLevel: Float
    @State private var bars: [Float] = Array(repeating: 0.0, count: 30)

    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            ForEach(0..<bars.count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.blue.opacity(0.7))
                    .frame(width: 6, height: CGFloat(bars[index]) * 80 + 4)
            }
        }
        .frame(maxWidth: .infinity)
        .onChange(of: audioLevel) { newLevel in
            updateBars(level: newLevel)
        }
    }

    private func updateBars(level: Float) {
        // Shift bars to the left
        bars.removeFirst()
        // Add new bar at the end with some randomization for visual effect
        let randomFactor = Float.random(in: 0.8...1.2)
        bars.append(min(1.0, level * randomFactor))
    }
}

// MARK: - Session View Model Extension
extension SessionViewModel {
    var session: Session? {
        // Expose session for sheet presentation
        return nil // This should return the actual session
    }
}

// MARK: - Previews
struct SessionView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let patient = Patient(context: context, name: "Test Patient", dateOfBirth: Date())
        let session = Session(context: context, patient: patient)

        return NavigationView {
            SessionView(session: session)
        }
    }
}
