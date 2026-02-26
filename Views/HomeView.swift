//
//  HomeView.swift
//  SLPNoteApp
//
//  Main dashboard view showing patient list
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showingAddPatient = false
    @State private var selectedPatient: Patient?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $viewModel.searchText)
                    .padding()

                // Patient list
                if viewModel.filteredPatients.isEmpty {
                    emptyStateView
                } else {
                    patientListView
                }
            }
            .navigationTitle("SLP Notes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddPatient = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddPatient) {
                AddPatientView { name, dob, tags in
                    viewModel.addPatient(name: name, dateOfBirth: dob, diagnosisTags: tags)
                }
            }
            .onAppear {
                viewModel.fetchPatients()
            }
        }
        .navigationViewStyle(.stack)
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No Patients")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Tap + to add your first patient")
                .font(.subheadline)
                .foregroundColor(.gray)

            Button {
                showingAddPatient = true
            } label: {
                Label("New Patient", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.top)
        }
        .frame(maxHeight: .infinity)
    }

    private var patientListView: some View {
        List {
            ForEach(viewModel.filteredPatients, id: \.id) { patient in
                NavigationLink(destination: PatientProfileView(patient: patient)) {
                    PatientRowView(patient: patient)
                }
            }
            .onDelete(perform: deletePatients)
        }
        .listStyle(.insetGrouped)
    }

    private func deletePatients(at offsets: IndexSet) {
        offsets.forEach { index in
            let patient = viewModel.filteredPatients[index]
            viewModel.deletePatient(patient)
        }
    }
}

// MARK: - Patient Row View
struct PatientRowView: View {
    let patient: Patient

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(patient.name)
                    .font(.headline)

                Spacer()

                if let lastSession = patient.lastSessionDate {
                    Text(lastSession, style: .date)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            if !patient.diagnosisTags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(patient.diagnosisTags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                }
            }

            HStack {
                Label("\(patient.sessionCount) sessions", systemImage: "doc.text")
                    .font(.caption)
                    .foregroundColor(.gray)

                Spacer()

                Text("Age \(patient.age)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Search Bar
struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            TextField("Search patients...", text: $text)
                .textFieldStyle(.plain)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Add Patient View
struct AddPatientView: View {
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var dateOfBirth = Date()
    @State private var diagnosisInput = ""
    @State private var diagnosisTags: [String] = []

    let onAdd: (String, Date, [String]) -> Void

    var body: some View {
        NavigationView {
            Form {
                Section("Patient Information") {
                    TextField("Full Name", text: $name)

                    DatePicker("Date of Birth", selection: $dateOfBirth, displayedComponents: .date)
                }

                Section("Diagnosis/Condition") {
                    HStack {
                        TextField("Add diagnosis", text: $diagnosisInput)

                        Button("Add") {
                            addDiagnosisTag()
                        }
                        .disabled(diagnosisInput.isEmpty)
                    }

                    if !diagnosisTags.isEmpty {
                        ForEach(diagnosisTags, id: \.self) { tag in
                            HStack {
                                Text(tag)
                                Spacer()
                                Button {
                                    diagnosisTags.removeAll { $0 == tag }
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                }

                Section {
                    Text("Common diagnoses: Stuttering, Apraxia, Aphasia, Articulation Disorder, Language Delay, Voice Disorder")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("New Patient")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onAdd(name, dateOfBirth, diagnosisTags)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func addDiagnosisTag() {
        let trimmed = diagnosisInput.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty && !diagnosisTags.contains(trimmed) {
            diagnosisTags.append(trimmed)
            diagnosisInput = ""
        }
    }
}

// MARK: - Previews
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
