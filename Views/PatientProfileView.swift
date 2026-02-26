//
//  PatientProfileView.swift
//  SLPNoteApp
//
//  Patient profile and session history view
//

import SwiftUI

struct PatientProfileView: View {
    let patient: Patient
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingNewSession = false
    @State private var selectedNoteFormat: NoteFormat = .soap

    var body: some View {
        List {
            // Patient info section
            Section("Patient Information") {
                InfoRow(label: "Name", value: patient.name)
                InfoRow(label: "Date of Birth", value: patient.dateOfBirth.formatted(date: .long, time: .omitted))
                InfoRow(label: "Age", value: "\(patient.age) years")

                if !patient.diagnosisTags.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Diagnoses:")
                            .font(.subheadline)
                            .foregroundColor(.gray)

                        FlowLayout(spacing: 8) {
                            ForEach(patient.diagnosisTags, id: \.self) { tag in
                                Text(tag)
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
            }

            // Session history section
            Section {
                Button {
                    showingNewSession = true
                } label: {
                    Label("Start New Session", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.blue.opacity(0.1))
            }

            Section("Session History (\(patient.sessionCount))") {
                if patient.sessionsArray.isEmpty {
                    Text("No sessions yet")
                        .foregroundColor(.gray)
                        .italic()
                } else {
                    ForEach(patient.sessionsArray, id: \.id) { session in
                        NavigationLink(destination: SessionDetailView(session: session)) {
                            SessionRowView(session: session)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(patient.name)
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingNewSession) {
            NewSessionSelectionView(patient: patient, onStart: { format in
                startNewSession(format: format)
            })
        }
    }

    private func startNewSession(format: NoteFormat) {
        let session = PersistenceController.shared.createSession(for: patient, noteFormat: format)
        showingNewSession = false
        // Navigation to session view would go here
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

// MARK: - Session Row
struct SessionRowView: View {
    let session: Session

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.dateFormatted)
                    .font(.headline)

                Spacer()

                Text(session.noteFormat)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.1))
                    .foregroundColor(.green)
                    .cornerRadius(6)
            }

            HStack(spacing: 16) {
                if session.hasAudio {
                    Label("Audio", systemImage: "waveform")
                        .font(.caption)
                        .foregroundColor(.blue)
                }

                if session.hasTranscript {
                    Label("Transcript", systemImage: "doc.text")
                        .font(.caption)
                        .foregroundColor(.purple)
                }

                if session.hasGeneratedNote {
                    Label("Note", systemImage: "checkmark.circle")
                        .font(.caption)
                        .foregroundColor(.green)
                }

                Spacer()

                if session.durationSeconds > 0 {
                    Text(session.durationFormatted)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - New Session Selection
struct NewSessionSelectionView: View {
    let patient: Patient
    let onStart: (NoteFormat) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var selectedFormat: NoteFormat = .soap

    var body: some View {
        NavigationView {
            Form {
                Section("Patient") {
                    Text(patient.name)
                        .font(.headline)
                }

                Section("Note Format") {
                    Picker("Format", selection: $selectedFormat) {
                        ForEach(NoteFormat.allCases, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(formatDescription(selectedFormat))
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Section {
                    Button {
                        onStart(selectedFormat)
                        dismiss()
                    } label: {
                        Label("Start Session", systemImage: "play.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func formatDescription(_ format: NoteFormat) -> String {
        switch format {
        case .soap:
            return "Subjective, Objective, Assessment, Plan"
        case .dap:
            return "Data, Assessment, Plan"
        case .progress:
            return "Comprehensive progress report"
        case .custom:
            return "Free-form custom notes"
        }
    }
}

// MARK: - Session Detail View
struct SessionDetailView: View {
    let session: Session

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Session metadata
                GroupBox("Session Details") {
                    VStack(alignment: .leading, spacing: 12) {
                        InfoRow(label: "Date", value: session.dateFormatted)
                        InfoRow(label: "Format", value: session.noteFormat)
                        InfoRow(label: "Duration", value: session.durationFormatted)
                    }
                    .padding(.vertical, 8)
                }

                // Transcript
                if session.hasTranscript {
                    GroupBox("Transcript") {
                        Text(session.rawTranscript)
                            .font(.body)
                            .padding()
                    }
                }

                // Generated note
                if session.hasGeneratedNote {
                    GroupBox("Generated Note") {
                        Text(session.generatedNote)
                            .font(.body)
                            .padding()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Session Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Flow Layout (for tags)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var frames: [CGRect] = []
        var size: CGSize = .zero

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }

                frames.append(CGRect(x: x, y: y, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}

// MARK: - Previews
struct PatientProfileView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let patient = Patient(context: context, name: "John Doe", dateOfBirth: Date(), diagnosisTags: ["Stuttering"])

        return NavigationView {
            PatientProfileView(patient: patient)
        }
        .environment(\.managedObjectContext, context)
    }
}
