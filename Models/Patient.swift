//
//  Patient.swift
//  SLPNoteApp
//
//  Core Data entity for patient management
//

import Foundation
import CoreData

@objc(Patient)
public class Patient: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var dateOfBirth: Date
    @NSManaged public var diagnosisTags: [String]
    @NSManaged public var createdAt: Date
    @NSManaged public var sessions: NSSet?
}

// MARK: - Convenience Initializer
extension Patient {
    convenience init(context: NSManagedObjectContext, name: String, dateOfBirth: Date, diagnosisTags: [String] = []) {
        self.init(context: context)
        self.id = UUID()
        self.name = name
        self.dateOfBirth = dateOfBirth
        self.diagnosisTags = diagnosisTags
        self.createdAt = Date()
    }
}

// MARK: - Session Relationship Helpers
extension Patient {
    var sessionsArray: [Session] {
        let set = sessions as? Set<Session> ?? []
        return set.sorted { $0.date > $1.date }
    }

    var lastSessionDate: Date? {
        return sessionsArray.first?.date
    }

    var sessionCount: Int {
        return sessions?.count ?? 0
    }
}

// MARK: - Computed Properties
extension Patient {
    var age: Int {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return ageComponents.year ?? 0
    }

    var diagnosisTagsString: String {
        return diagnosisTags.joined(separator: ", ")
    }
}
