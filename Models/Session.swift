//
//  Session.swift
//  SLPNoteApp
//
//  Core Data entity for therapy session records
//

import Foundation
import CoreData

enum NoteFormat: String, CaseIterable {
    case soap = "SOAP"
    case dap = "DAP"
    case progress = "Progress Report"
    case custom = "Custom"
}

@objc(Session)
public class Session: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var patient: Patient?
    @NSManaged public var date: Date
    @NSManaged public var audioFileURL: String?
    @NSManaged public var rawTranscript: String
    @NSManaged public var noteFormat: String
    @NSManaged public var generatedNote: String
    @NSManaged public var durationSeconds: Int32
}

// MARK: - Convenience Initializer
extension Session {
    convenience init(
        context: NSManagedObjectContext,
        patient: Patient,
        noteFormat: NoteFormat = .soap,
        rawTranscript: String = "",
        audioFileURL: String? = nil
    ) {
        self.init(context: context)
        self.id = UUID()
        self.patient = patient
        self.date = Date()
        self.noteFormat = noteFormat.rawValue
        self.rawTranscript = rawTranscript
        self.audioFileURL = audioFileURL
        self.generatedNote = ""
        self.durationSeconds = 0
    }
}

// MARK: - Computed Properties
extension Session {
    var noteFormatEnum: NoteFormat {
        return NoteFormat(rawValue: noteFormat) ?? .soap
    }

    var durationFormatted: String {
        let minutes = Int(durationSeconds) / 60
        let seconds = Int(durationSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    var hasAudio: Bool {
        return audioFileURL != nil && !(audioFileURL?.isEmpty ?? true)
    }

    var hasTranscript: Bool {
        return !rawTranscript.isEmpty
    }

    var hasGeneratedNote: Bool {
        return !generatedNote.isEmpty
    }
}
