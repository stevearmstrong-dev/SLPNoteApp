//
//  PersistenceController.swift
//  SLPNoteApp
//
//  Core Data stack management
//

import CoreData
import Foundation

struct PersistenceController {
    static let shared = PersistenceController()

    // Preview instance for SwiftUI previews
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext

        // Create sample data for previews
        let patient1 = Patient(
            context: viewContext,
            name: "John Smith",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -35, to: Date())!,
            diagnosisTags: ["Stuttering", "Apraxia"]
        )

        let patient2 = Patient(
            context: viewContext,
            name: "Sarah Johnson",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -8, to: Date())!,
            diagnosisTags: ["Articulation Disorder"]
        )

        // Create sample sessions
        let session1 = Session(
            context: viewContext,
            patient: patient1,
            noteFormat: .soap,
            rawTranscript: "Patient reported feeling more confident with speech techniques. Practiced breathing exercises for 15 minutes."
        )
        session1.durationSeconds = 1800 // 30 minutes
        session1.generatedNote = "Sample SOAP note content"

        let session2 = Session(
            context: viewContext,
            patient: patient2,
            noteFormat: .dap,
            rawTranscript: "Child engaged well with articulation activities. Practiced /r/ sound in initial position."
        )
        session2.durationSeconds = 2700 // 45 minutes

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }

        return controller
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "SLPNoteApp")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        // Enable encryption for privacy
        guard let description = container.persistentStoreDescriptions.first else {
            fatalError("Failed to retrieve persistent store description")
        }

        // Set store options
        description.setOption(FileProtectionType.complete as NSObject, forKey: NSPersistentStoreFileProtectionKey)

        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Save Context
    func save() {
        let context = container.viewContext

        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("Error saving context: \(nsError), \(nsError.userInfo)")
            }
        }
    }

    // MARK: - Patient CRUD Operations
    func createPatient(name: String, dateOfBirth: Date, diagnosisTags: [String] = []) -> Patient {
        let patient = Patient(
            context: container.viewContext,
            name: name,
            dateOfBirth: dateOfBirth,
            diagnosisTags: diagnosisTags
        )
        save()
        return patient
    }

    func fetchAllPatients() -> [Patient] {
        let request: NSFetchRequest<Patient> = Patient.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Patient.name, ascending: true)]

        do {
            return try container.viewContext.fetch(request)
        } catch {
            print("Error fetching patients: \(error)")
            return []
        }
    }

    func deletePatient(_ patient: Patient) {
        container.viewContext.delete(patient)
        save()
    }

    // MARK: - Session CRUD Operations
    func createSession(for patient: Patient, noteFormat: NoteFormat = .soap) -> Session {
        let session = Session(
            context: container.viewContext,
            patient: patient,
            noteFormat: noteFormat
        )
        save()
        return session
    }

    func deleteSession(_ session: Session) {
        // Delete associated audio file if exists
        if let audioPath = session.audioFileURL {
            let fileURL = URL(fileURLWithPath: audioPath)
            try? FileManager.default.removeItem(at: fileURL)
        }

        container.viewContext.delete(session)
        save()
    }
}

// MARK: - Fetch Request Extensions
extension Patient {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Patient> {
        return NSFetchRequest<Patient>(entityName: "Patient")
    }
}

extension Session {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Session> {
        return NSFetchRequest<Session>(entityName: "Session")
    }
}
