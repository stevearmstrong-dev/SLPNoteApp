//
//  SettingsView.swift
//  SLPNoteApp
//
//  App settings and preferences view
//

import SwiftUI
import LocalAuthentication

struct SettingsView: View {
    @AppStorage("slpName") private var slpName = ""
    @AppStorage("slpCredentials") private var slpCredentials = ""
    @AppStorage("defaultNoteFormat") private var defaultNoteFormat = "SOAP"
    @AppStorage("appLockEnabled") private var appLockEnabled = false
    @AppStorage("useFaceID") private var useFaceID = true

    @State private var showingTemplateEditor = false
    @State private var biometricType: BiometricType = .none
    @State private var showingAbout = false

    var body: some View {
        NavigationView {
            Form {
                // SLP Information
                Section("Clinician Information") {
                    TextField("Full Name", text: $slpName)
                        .textContentType(.name)

                    TextField("Credentials (e.g., CCC-SLP, M.S.)", text: $slpCredentials)
                        .textContentType(.jobTitle)

                    Text("This information will appear in note headers and PDF exports")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                // Note Preferences
                Section("Note Preferences") {
                    Picker("Default Note Format", selection: $defaultNoteFormat) {
                        ForEach(NoteFormat.allCases, id: \.rawValue) { format in
                            Text(format.rawValue).tag(format.rawValue)
                        }
                    }

                    NavigationLink("Edit Note Templates") {
                        TemplateEditorView()
                    }
                }

                // Security
                Section("Security") {
                    Toggle("App Lock", isOn: $appLockEnabled)

                    if appLockEnabled && biometricType != .none {
                        Toggle(biometricType == .faceID ? "Use Face ID" : "Use Touch ID", isOn: $useFaceID)
                            .disabled(biometricType == .none)
                    }

                    if appLockEnabled {
                        Text("The app will require authentication when opened")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }

                // Data Management
                Section("Data") {
                    Button("Export All Data") {
                        exportData()
                    }

                    Button("Clear Cache") {
                        clearCache()
                    }

                    NavigationLink("Privacy Policy") {
                        PrivacyPolicyView()
                    }
                }

                // About
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.gray)
                    }

                    Button("About SLP Notes") {
                        showingAbout = true
                    }
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                checkBiometricType()
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
        }
    }

    // MARK: - Helper Methods
    private func checkBiometricType() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometricType = context.customBiometryType
        } else {
            biometricType = .none
        }
    }

    private func exportData() {
        // Export functionality would go here
        print("Exporting data...")
    }

    private func clearCache() {
        // Clear cache functionality
        print("Clearing cache...")
    }
}

// MARK: - Biometric Type
enum BiometricType {
    case none
    case faceID
    case touchID
    case opticID
}

extension LAContext {
    var customBiometryType: BiometricType {
        if #available(iOS 11.0, *) {
            switch self.biometryType {
            case .faceID:
                return .faceID
            case .touchID:
                return .touchID
            case .opticID:
                return .opticID
            case .none:
                return .none
            @unknown default:
                return .none
            }
        } else {
            return canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) ? .touchID : .none
        }
    }
}

// MARK: - Template Editor View
struct TemplateEditorView: View {
    @State private var templates: [String] = ["SOAP", "DAP", "Progress Report", "Custom"]

    var body: some View {
        List {
            Section("Available Templates") {
                ForEach(templates, id: \.self) { template in
                    NavigationLink(template) {
                        TemplateDetailView(templateName: template)
                    }
                }
            }

            Section {
                Button {
                    // Add custom template
                } label: {
                    Label("Add Custom Template", systemImage: "plus.circle")
                }
            }
        }
        .navigationTitle("Note Templates")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Template Detail View
struct TemplateDetailView: View {
    let templateName: String
    @State private var sections: [String] = []

    var body: some View {
        List {
            Section("Template Sections") {
                ForEach(getSectionsForTemplate(), id: \.self) { section in
                    Text(section)
                }
            }

            Section {
                Text("Customize section prompts and keywords here")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .navigationTitle(templateName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func getSectionsForTemplate() -> [String] {
        switch templateName {
        case "SOAP":
            return ["Subjective", "Objective", "Assessment", "Plan"]
        case "DAP":
            return ["Data", "Assessment", "Plan"]
        case "Progress Report":
            return ["Background", "Progress", "Current Status", "Recommendations"]
        default:
            return ["Custom Section"]
        }
    }
}

// MARK: - Privacy Policy View
struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Privacy Policy")
                    .font(.title)
                    .fontWeight(.bold)

                Text("""
                SLP Notes is a privacy-first application. All data is stored locally on your device.

                Data Storage:
                • All patient information is stored locally in an encrypted database
                • Audio recordings are saved locally on your device
                • No data is ever transmitted to external servers

                Speech Recognition:
                • Uses Apple's on-device Speech Framework
                • Transcription happens entirely on your device
                • No audio or transcript data is sent to cloud services

                Security:
                • Core Data storage is encrypted with file protection
                • Optional Face ID/Touch ID app lock
                • No tracking or analytics

                Your Responsibilities:
                • Backup your device regularly
                • Ensure your device is secure
                • Follow HIPAA guidelines when handling patient data
                """)
                .font(.body)
            }
            .padding()
        }
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - About View
struct AboutView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "waveform.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text("SLP Notes")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Version 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.gray)

                    Divider()
                        .padding(.vertical)

                    VStack(alignment: .leading, spacing: 16) {
                        Text("A privacy-first iOS app for Speech-Language Pathologists")
                            .font(.body)

                        Text("Features:")
                            .font(.headline)
                            .padding(.top)

                        FeatureRow(icon: "lock.shield", text: "100% on-device processing")
                        FeatureRow(icon: "mic.circle", text: "Live audio recording")
                        FeatureRow(icon: "waveform", text: "Real-time transcription")
                        FeatureRow(icon: "doc.text", text: "Auto-generated clinical notes")
                        FeatureRow(icon: "square.and.arrow.down", text: "PDF export")
                        FeatureRow(icon: "shield.checkered", text: "HIPAA-compliant design")
                    }
                    .padding()
                }
                .padding()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 30)

            Text(text)
                .font(.body)
        }
    }
}

// MARK: - Previews
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
