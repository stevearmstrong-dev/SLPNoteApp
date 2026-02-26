//
//  HomeViewModel.swift
//  SLPNoteApp
//
//  ViewModel for the home screen
//

import Foundation
import CoreData
import Combine

class HomeViewModel: ObservableObject {
    @Published var patients: [Patient] = []
    @Published var searchText: String = ""
    @Published var showingAddPatient = false
    @Published var errorMessage: String?

    private let persistence: PersistenceController
    private var cancellables = Set<AnyCancellable>()

    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
        fetchPatients()
        setupSearch()
    }

    var filteredPatients: [Patient] {
        if searchText.isEmpty {
            return patients
        } else {
            return patients.filter { patient in
                patient.name.localizedCaseInsensitiveContains(searchText) ||
                patient.diagnosisTags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
    }

    func fetchPatients() {
        patients = persistence.fetchAllPatients()
    }

    func addPatient(name: String, dateOfBirth: Date, diagnosisTags: [String]) {
        guard !name.isEmpty else {
            errorMessage = "Patient name cannot be empty"
            return
        }

        _ = persistence.createPatient(name: name, dateOfBirth: dateOfBirth, diagnosisTags: diagnosisTags)
        fetchPatients()
    }

    func deletePatient(_ patient: Patient) {
        persistence.deletePatient(patient)
        fetchPatients()
    }

    private func setupSearch() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
}
