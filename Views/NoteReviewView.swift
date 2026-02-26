//
//  NoteReviewView.swift
//  SLPNoteApp
//
//  View for reviewing and editing generated notes
//

import SwiftUI

struct NoteReviewView: View {
    @StateObject private var viewModel: NoteViewModel
    @Environment(\.dismiss) var dismiss
    @State private var editingSection: EditableSection?
    @State private var editText: String = ""

    init(session: Session) {
        _viewModel = StateObject(wrappedValue: NoteViewModel(session: session))
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Section-based editing
                    if !viewModel.sections.isEmpty {
                        ForEach(Array(viewModel.sections.keys.sorted()), id: \.self) { sectionName in
                            SectionEditView(
                                title: sectionName,
                                content: viewModel.sections[sectionName] ?? "",
                                onEdit: {
                                    editingSection = EditableSection(name: sectionName)
                                    editText = viewModel.sections[sectionName] ?? ""
                                }
                            )
                        }
                    } else {
                        // Full note view if no sections
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Note Content")
                                .font(.headline)

                            Text(viewModel.noteText)
                                .font(.body)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }
                        .padding()
                    }
                }
                .padding()
            }
            .navigationTitle("Review Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            viewModel.copyToClipboard()
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                        }

                        Button {
                            viewModel.exportToPDF()
                        } label: {
                            Label("Export PDF", systemImage: "arrow.down.doc")
                        }

                        Button {
                            viewModel.shareNote()
                        } label: {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingShareSheet) {
                ShareSheet(items: viewModel.shareItems)
            }
            .sheet(item: $editingSection) { section in
                SectionEditSheet(
                    sectionName: section.name,
                    text: $editText,
                    onSave: {
                        viewModel.updateSection(name: section.name, content: editText)
                        editingSection = nil
                    }
                )
            }
            .alert("Success", isPresented: .constant(viewModel.successMessage != nil)) {
                Button("OK") {
                    viewModel.successMessage = nil
                }
            } message: {
                if let success = viewModel.successMessage {
                    Text(success)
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
    }
}

// MARK: - Editable Section
struct EditableSection: Identifiable {
    let id = UUID()
    let name: String
}

// MARK: - Section Edit View
struct SectionEditView: View {
    let title: String
    let content: String
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.blue)

                Spacer()

                Button {
                    onEdit()
                } label: {
                    Image(systemName: "pencil.circle")
                        .font(.title3)
                        .foregroundColor(.blue)
                }
            }

            Text(content)
                .font(.body)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
}

// MARK: - Section Edit Sheet
struct SectionEditSheet: View {
    let sectionName: String
    @Binding var text: String
    let onSave: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            VStack {
                TextEditor(text: $text)
                    .font(.body)
                    .padding(8)
            }
            .navigationTitle("Edit \(sectionName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Previews
struct NoteReviewView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let patient = Patient(context: context, name: "Test Patient", dateOfBirth: Date())
        let session = Session(context: context, patient: patient)
        session.generatedNote = """
        SUBJECTIVE:
        Patient reported feeling more confident.

        OBJECTIVE:
        Practiced breathing exercises for 15 minutes with 80% accuracy.

        ASSESSMENT:
        Patient is progressing well with therapy goals.

        PLAN:
        Continue current exercises and add new vocal techniques.
        """

        return NoteReviewView(session: session)
    }
}
