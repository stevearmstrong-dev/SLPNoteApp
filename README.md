# SLP Notes - Speech-Language Pathology Session Note Generator

A privacy-first iOS/iPadOS app for Speech-Language Pathologists that records therapy sessions, transcribes them on-device, and auto-generates clinical notes in SOAP, DAP, or Progress Report formats.

## Features

- **100% On-Device Processing**: All transcription and note generation happens locally. No data ever leaves your device.
- **Live Audio Recording**: Record therapy sessions with real-time waveform visualization
- **Real-Time Transcription**: Uses Apple's Speech Framework for on-device speech-to-text
- **Auto-Generated Notes**: Template-based note generation supporting:
  - SOAP (Subjective, Objective, Assessment, Plan)
  - DAP (Data, Assessment, Plan)
  - Progress Reports
  - Custom formats
- **Patient Management**: Store patient information with diagnosis tags and session history
- **Inline Editing**: Review and edit generated notes section by section
- **PDF Export**: Export notes as professional PDFs with headers and footers
- **Privacy & Security**:
  - Encrypted Core Data storage
  - Optional Face ID / Touch ID app lock
  - HIPAA-compliant design
  - No tracking or analytics

## Tech Stack

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Architecture**: MVVM
- **Transcription**: Apple Speech Framework (`SFSpeechRecognizer`)
- **Storage**: Core Data (local, encrypted)
- **PDF Export**: PDFKit
- **Audio Recording**: AVFoundation
- **Authentication**: LocalAuthentication (Face ID / Touch ID)

## Project Structure

```
SLPNoteApp/
├── App/
│   └── SLPNoteAppApp.swift          # Main app entry point
├── Models/
│   ├── Patient.swift                 # Core Data entity
│   ├── Session.swift                 # Core Data entity
│   ├── PersistenceController.swift   # Core Data stack
│   └── SLPNoteApp.xcdatamodeld/     # Core Data model file
├── Services/
│   ├── SpeechRecognitionService.swift
│   ├── AudioRecorderService.swift
│   ├── NoteGeneratorService.swift
│   ├── PDFExportService.swift
│   └── AuthenticationService.swift
├── Views/
│   ├── HomeView.swift
│   ├── PatientProfileView.swift
│   ├── SessionView.swift
│   ├── NoteReviewView.swift
│   └── SettingsView.swift
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── SessionViewModel.swift
│   └── NoteViewModel.swift
└── Resources/
    └── NoteTemplates.json
```

## Setup Instructions

### 1. Open in Xcode

1. Open Xcode (version 15.0 or later)
2. File → New → Project → iOS → App
3. Product Name: `SLPNoteApp`
4. Interface: SwiftUI
5. Language: Swift
6. Storage: Core Data

### 2. Add Project Files

Copy all the files from this repository into your Xcode project following the folder structure above.

### 3. Configure Info.plist

Add the required privacy descriptions (already provided in Info.plist):
- `NSMicrophoneUsageDescription`
- `NSSpeechRecognitionUsageDescription`
- `NSFaceIDUsageDescription`

### 4. Add Capabilities

In Xcode, select your project target:
1. Signing & Capabilities tab
2. Add capability: **Background Modes** (if needed for audio recording)
3. Add capability: **Data Protection** (for encryption)

### 5. Core Data Model Setup

The Core Data model file (`SLPNoteApp.xcdatamodeld`) is included. Make sure it's added to your target.

### 6. Build and Run

1. Select a simulator or connected iOS device (iOS 16.0+)
2. Press ⌘R to build and run

## Usage

### Adding a Patient

1. Tap the + button on the Home screen
2. Enter patient name, date of birth, and diagnosis tags
3. Tap Save

### Recording a Session

1. Select a patient from the list
2. Tap "Start New Session"
3. Choose note format (SOAP, DAP, Progress Report, or Custom)
4. Use the **Live Record** tab to record in real-time with live transcription
5. Or use the **Post-Session** tab to import audio or type manually
6. Tap "Generate Notes" to create structured clinical notes

### Reviewing and Editing Notes

1. Edit individual sections by tapping the pencil icon
2. Export to PDF using the menu (⋯)
3. Copy to clipboard or share via email
4. Save to patient record

### Settings

- Configure your name and credentials (appears in PDFs)
- Set default note format
- Enable/disable app lock with Face ID/Touch ID
- Customize note templates

## Privacy & HIPAA Compliance

- **No Cloud Storage**: All data stays on your device
- **Encryption**: Core Data uses iOS file protection
- **No Analytics**: No tracking or data collection
- **Local Processing**: Speech recognition happens on-device
- **Secure Deletion**: Deleting a patient removes all associated data

**Important**: While this app is designed with privacy in mind, you are responsible for:
- Keeping your device secure
- Regular backups
- Following your organization's HIPAA policies
- Protecting patient information

## Future Enhancements

- Core ML integration for improved note generation
- Apple Watch companion app
- EHR export support
- iCloud sync (opt-in, encrypted)
- Multiple SLP users
- Custom report templates
- Voice commands during sessions

## Requirements

- iOS 16.0+ or iPadOS 16.0+
- Xcode 15.0+
- Swift 5.9+

## License

This is a demonstration project. Use at your own discretion and ensure compliance with all applicable healthcare privacy regulations.

## Support

For issues or questions, please refer to the project documentation or consult with your development team.

---

**Disclaimer**: This app is provided as-is. Always verify generated notes for accuracy and completeness before using in clinical practice.
