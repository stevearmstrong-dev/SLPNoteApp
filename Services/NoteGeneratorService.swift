//
//  NoteGeneratorService.swift
//  SLPNoteApp
//
//  Generates structured clinical notes from transcripts using template-based logic
//

import Foundation

struct GeneratedNote {
    let format: NoteFormat
    let sections: [String: String]
    let fullNote: String
}

class NoteGeneratorService {
    static let shared = NoteGeneratorService()

    private var templates: [String: NoteTemplate] = [:]

    init() {
        loadTemplates()
    }

    // MARK: - Main Generation Method
    func generateNote(from transcript: String, format: NoteFormat, patientName: String = "", slpName: String = "") -> GeneratedNote {
        let sections = extractSections(from: transcript, format: format)
        let fullNote = formatNote(sections: sections, format: format, patientName: patientName, slpName: slpName)

        return GeneratedNote(format: format, sections: sections, fullNote: fullNote)
    }

    // MARK: - Section Extraction
    private func extractSections(from transcript: String, format: NoteFormat) -> [String: String] {
        let sentences = splitIntoSentences(transcript)

        switch format {
        case .soap:
            return extractSOAPSections(from: sentences)
        case .dap:
            return extractDAPSections(from: sentences)
        case .progress:
            return extractProgressSections(from: sentences)
        case .custom:
            return extractCustomSections(from: sentences)
        }
    }

    // MARK: - SOAP Note Extraction
    private func extractSOAPSections(from sentences: [String]) -> [String: String] {
        var subjective: [String] = []
        var objective: [String] = []
        var assessment: [String] = []
        var plan: [String] = []

        for sentence in sentences {
            let lower = sentence.lowercased()

            // Subjective: Patient/caregiver reported information
            if containsSubjectiveKeywords(lower) {
                subjective.append(sentence)
            }
            // Objective: Observed behaviors, tasks, measurements
            else if containsObjectiveKeywords(lower) {
                objective.append(sentence)
            }
            // Assessment: Clinical judgments
            else if containsAssessmentKeywords(lower) {
                assessment.append(sentence)
            }
            // Plan: Next steps, homework, follow-up
            else if containsPlanKeywords(lower) {
                plan.append(sentence)
            }
            // Default to objective if unclear
            else {
                objective.append(sentence)
            }
        }

        return [
            "Subjective": subjective.isEmpty ? "No subjective information reported." : subjective.joined(separator: " "),
            "Objective": objective.isEmpty ? "No objective observations recorded." : objective.joined(separator: " "),
            "Assessment": assessment.isEmpty ? "Assessment to be completed." : assessment.joined(separator: " "),
            "Plan": plan.isEmpty ? "Plan to be determined." : plan.joined(separator: " ")
        ]
    }

    // MARK: - DAP Note Extraction
    private func extractDAPSections(from sentences: [String]) -> [String: String] {
        var data: [String] = []
        var assessment: [String] = []
        var plan: [String] = []

        for sentence in sentences {
            let lower = sentence.lowercased()

            if containsAssessmentKeywords(lower) {
                assessment.append(sentence)
            } else if containsPlanKeywords(lower) {
                plan.append(sentence)
            } else {
                data.append(sentence)
            }
        }

        return [
            "Data": data.isEmpty ? "No session data recorded." : data.joined(separator: " "),
            "Assessment": assessment.isEmpty ? "Assessment to be completed." : assessment.joined(separator: " "),
            "Plan": plan.isEmpty ? "Plan to be determined." : plan.joined(separator: " ")
        ]
    }

    // MARK: - Progress Report Extraction
    private func extractProgressSections(from sentences: [String]) -> [String: String] {
        var background: [String] = []
        var progress: [String] = []
        var currentStatus: [String] = []
        var recommendations: [String] = []

        for sentence in sentences {
            let lower = sentence.lowercased()

            if containsProgressKeywords(lower) {
                progress.append(sentence)
            } else if containsPlanKeywords(lower) || lower.contains("recommend") {
                recommendations.append(sentence)
            } else if containsSubjectiveKeywords(lower) {
                background.append(sentence)
            } else {
                currentStatus.append(sentence)
            }
        }

        return [
            "Background": background.isEmpty ? "Background information to be added." : background.joined(separator: " "),
            "Progress": progress.isEmpty ? "Progress to be documented." : progress.joined(separator: " "),
            "Current Status": currentStatus.isEmpty ? "Current status to be documented." : currentStatus.joined(separator: " "),
            "Recommendations": recommendations.isEmpty ? "Recommendations to be determined." : recommendations.joined(separator: " ")
        ]
    }

    // MARK: - Custom Note Extraction
    private func extractCustomSections(from sentences: [String]) -> [String: String] {
        return [
            "Session Notes": sentences.joined(separator: " ")
        ]
    }

    // MARK: - Keyword Detection
    private func containsSubjectiveKeywords(_ text: String) -> Bool {
        let keywords = ["patient reported", "parent said", "caregiver stated", "client mentioned",
                       "feels", "wants to", "goal is", "complaint", "concerned about"]
        return keywords.contains { text.contains($0) }
    }

    private func containsObjectiveKeywords(_ text: String) -> Bool {
        let keywords = ["practiced", "completed", "performed", "demonstrated", "achieved",
                       "accuracy", "score", "trials", "minutes", "repetitions", "attempts",
                       "observed", "exhibited", "presented with", "engaged in"]
        return keywords.contains { text.contains($0) }
    }

    private func containsAssessmentKeywords(_ text: String) -> Bool {
        let keywords = ["progressing", "improving", "declining", "maintaining", "plateaued",
                       "appropriate", "age-appropriate", "delayed", "impaired", "functional",
                       "appears", "seems", "demonstrates ability", "struggles with", "difficulty with"]
        return keywords.contains { text.contains($0) }
    }

    private func containsPlanKeywords(_ text: String) -> Bool {
        let keywords = ["continue", "next session", "will work on", "homework", "practice",
                       "follow-up", "recommend", "suggest", "plan to", "upcoming", "scheduled"]
        return keywords.contains { text.contains($0) }
    }

    private func containsProgressKeywords(_ text: String) -> Bool {
        let keywords = ["progress", "improvement", "gained", "achieved", "mastered",
                       "developed", "increased", "decreased", "from baseline", "over the past"]
        return keywords.contains { text.contains($0) }
    }

    // MARK: - Note Formatting
    private func formatNote(sections: [String: String], format: NoteFormat, patientName: String, slpName: String) -> String {
        let date = Date()
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        let dateString = formatter.string(from: date)

        var note = ""

        // Header
        note += "SPEECH-LANGUAGE PATHOLOGY SESSION NOTE\n"
        note += String(repeating: "=", count: 50) + "\n\n"

        if !patientName.isEmpty {
            note += "Patient: \(patientName)\n"
        }
        note += "Date: \(dateString)\n"
        note += "Note Type: \(format.rawValue)\n"

        if !slpName.isEmpty {
            note += "Clinician: \(slpName)\n"
        }

        note += "\n" + String(repeating: "-", count: 50) + "\n\n"

        // Sections based on format
        let orderedKeys: [String]
        switch format {
        case .soap:
            orderedKeys = ["Subjective", "Objective", "Assessment", "Plan"]
        case .dap:
            orderedKeys = ["Data", "Assessment", "Plan"]
        case .progress:
            orderedKeys = ["Background", "Progress", "Current Status", "Recommendations"]
        case .custom:
            orderedKeys = Array(sections.keys)
        }

        for key in orderedKeys {
            if let content = sections[key] {
                note += "\(key.uppercased()):\n"
                note += "\(content)\n\n"
            }
        }

        // Footer
        note += String(repeating: "-", count: 50) + "\n"
        if !slpName.isEmpty {
            note += "\nSigned: \(slpName)\n"
        }
        note += "Generated: \(Date())\n"

        return note
    }

    // MARK: - Utility
    private func splitIntoSentences(_ text: String) -> [String] {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let sentences = cleaned.components(separatedBy: CharacterSet(charactersIn: ".!?"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return sentences
    }

    private func loadTemplates() {
        // Load templates from JSON if available
        // For now, using hard-coded template logic
        // Future enhancement: load from NoteTemplates.json
    }
}

// MARK: - Template Structure (for future JSON loading)
struct NoteTemplate: Codable {
    let format: String
    let sections: [TemplateSection]
}

struct TemplateSection: Codable {
    let name: String
    let keywords: [String]
    let prompt: String
}
