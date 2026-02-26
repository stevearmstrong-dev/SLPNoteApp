//
//  NoteViewModel.swift
//  SLPNoteApp
//
//  ViewModel for note review and editing
//

import Foundation
import UIKit

class NoteViewModel: ObservableObject {
    @Published var noteText: String
    @Published var sections: [String: String] = [:]
    @Published var showingShareSheet = false
    @Published var shareItems: [Any] = []
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let session: Session
    private let noteFormat: NoteFormat
    private let persistence: PersistenceController

    init(session: Session, persistence: PersistenceController = .shared) {
        self.session = session
        self.noteFormat = session.noteFormatEnum
        self.noteText = session.generatedNote
        self.persistence = persistence

        parseSections()
    }

    // MARK: - Section Parsing
    private func parseSections() {
        let lines = noteText.components(separatedBy: "\n")
        var currentSection: String?
        var currentContent: [String] = []

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // Check if this is a section header (all caps followed by colon)
            if trimmed.hasSuffix(":") && trimmed.uppercased() == trimmed {
                // Save previous section
                if let section = currentSection, !currentContent.isEmpty {
                    sections[section] = currentContent.joined(separator: "\n")
                }

                // Start new section
                currentSection = String(trimmed.dropLast())
                currentContent = []
            } else if !trimmed.isEmpty {
                currentContent.append(trimmed)
            }
        }

        // Save last section
        if let section = currentSection, !currentContent.isEmpty {
            sections[section] = currentContent.joined(separator: "\n")
        }
    }

    // MARK: - Editing
    func updateSection(name: String, content: String) {
        sections[name] = content
        regenerateNoteText()
    }

    func updateFullNote(content: String) {
        noteText = content
        session.generatedNote = content
        persistence.save()
    }

    private func regenerateNoteText() {
        // Rebuild full note from edited sections
        var lines: [String] = []

        // Get ordered section keys based on note format
        let orderedKeys = getOrderedSectionKeys()

        for key in orderedKeys {
            if let content = sections[key], !content.isEmpty {
                lines.append("\(key.uppercased()):")
                lines.append(content)
                lines.append("")
            }
        }

        noteText = lines.joined(separator: "\n")
        session.generatedNote = noteText
        persistence.save()
    }

    private func getOrderedSectionKeys() -> [String] {
        switch noteFormat {
        case .soap:
            return ["SUBJECTIVE", "OBJECTIVE", "ASSESSMENT", "PLAN"]
        case .dap:
            return ["DATA", "ASSESSMENT", "PLAN"]
        case .progress:
            return ["BACKGROUND", "PROGRESS", "CURRENT STATUS", "RECOMMENDATIONS"]
        case .custom:
            return Array(sections.keys.sorted())
        }
    }

    // MARK: - Export Actions
    func copyToClipboard() {
        UIPasteboard.general.string = noteText
        successMessage = "Note copied to clipboard"
    }

    func exportToPDF() {
        guard let patient = session.patient else {
            errorMessage = "Cannot export: No patient associated with session"
            return
        }

        // Get SLP info from UserDefaults (set in Settings)
        let slpName = UserDefaults.standard.string(forKey: "slpName") ?? ""
        let slpCredentials = UserDefaults.standard.string(forKey: "slpCredentials") ?? ""

        guard let pdfData = PDFExportService.shared.generatePDF(
            noteText: noteText,
            patientName: patient.name,
            sessionDate: session.date,
            noteFormat: noteFormat,
            slpName: slpName,
            slpCredentials: slpCredentials
        ) else {
            errorMessage = "Failed to generate PDF"
            return
        }

        // Save to file
        let fileName = "SLP_Note_\(patient.name)_\(session.date.formatted(date: .abbreviated, time: .omitted)).pdf"
        if let fileURL = PDFExportService.shared.savePDFToFile(pdfData, fileName: fileName) {
            shareItems = [fileURL]
            showingShareSheet = true
        } else {
            errorMessage = "Failed to save PDF"
        }
    }

    func shareNote() {
        shareItems = [noteText]
        showingShareSheet = true
    }

    // MARK: - Save
    func saveNote() {
        session.generatedNote = noteText
        persistence.save()
        successMessage = "Note saved successfully"
    }
}
