# SLP Notes - Xcode Setup Guide

## Quick Start

Follow these steps to get the SLP Notes app running in Xcode.

## Step 1: Create New Xcode Project

1. Open **Xcode** (version 15.0 or later)
2. Select **File → New → Project**
3. Choose **iOS → App**
4. Configure your project:
   - **Product Name**: `SLPNoteApp`
   - **Team**: Your development team
   - **Organization Identifier**: `com.yourcompany` (or your identifier)
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Storage**: **Core Data** ✓ (Check this box!)
   - **Include Tests**: Optional
5. Click **Next** and choose a save location

## Step 2: Organize Files in Xcode

### Delete Default Files

Xcode will create some default files. Delete these:
- `ContentView.swift` (we have our own views)
- Default Core Data model (we'll replace it)

### Add Project Groups

In Xcode's Project Navigator, create these groups (right-click → New Group):
- App
- Models
- Services
- Views
- ViewModels
- Resources

### Move Files to Groups

Drag each file from the provided structure into the appropriate group in Xcode:

```
SLPNoteApp/
├── App/
│   └── SLPNoteAppApp.swift
├── Models/
│   ├── Patient.swift
│   ├── Session.swift
│   ├── PersistenceController.swift
│   └── SLPNoteApp.xcdatamodeld/
├── Services/
│   ├── AudioRecorderService.swift
│   ├── AuthenticationService.swift
│   ├── NoteGeneratorService.swift
│   ├── PDFExportService.swift
│   └── SpeechRecognitionService.swift
├── Views/
│   ├── HomeView.swift
│   ├── NoteReviewView.swift
│   ├── PatientProfileView.swift
│   ├── SessionView.swift
│   └── SettingsView.swift
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── NoteViewModel.swift
│   └── SessionViewModel.swift
└── Resources/
    └── NoteTemplates.json
```

## Step 3: Configure Info.plist

1. Select your project in the navigator
2. Select the **SLPNoteApp** target
3. Go to the **Info** tab
4. Add these custom keys by clicking the **+** button:

| Key | Type | Value |
|-----|------|-------|
| Privacy - Microphone Usage Description | String | SLP Notes needs access to your microphone to record therapy sessions and provide real-time transcription. |
| Privacy - Speech Recognition Usage Description | String | SLP Notes uses speech recognition to transcribe therapy sessions on-device. No audio data is sent to external servers. |
| Privacy - Face ID Usage Description | String | SLP Notes uses Face ID to securely lock and unlock the app, protecting patient privacy. |

**Or** replace the entire Info.plist with the provided `Info.plist` file.

## Step 4: Configure Capabilities

1. Select your project → Target → **Signing & Capabilities**
2. Add these capabilities:

### Background Modes (Optional)
- Click **+ Capability**
- Search for and add **Background Modes**
- Check: **Audio, AirPlay, and Picture in Picture** (if you want background recording)

### App Sandbox (for macOS - not needed for iOS)
- Not required for iOS

## Step 5: Core Data Model

### Replace the Default Model

1. Delete the default `SLPNoteApp.xcdatamodeld` that Xcode created
2. Add the provided `SLPNoteApp.xcdatamodeld` folder to the Models group
3. Open the `.xcdatamodel` file and verify it contains:
   - **Patient** entity with attributes: id, name, dateOfBirth, diagnosisTags, createdAt
   - **Session** entity with attributes: id, date, audioFileURL, rawTranscript, noteFormat, generatedNote, durationSeconds
   - Relationship: Patient.sessions ↔ Session.patient

### Verify Model in Code

Make sure `PersistenceController.swift` references the correct model name:
```swift
container = NSPersistentContainer(name: "SLPNoteApp")
```

## Step 6: Build Settings

1. Set **Deployment Target**: iOS 16.0 or later
2. Set **Supported Destinations**: iPhone, iPad

## Step 7: Build and Run

1. Select a simulator (iPhone 15 Pro or iPad Pro recommended)
2. Press **⌘R** or click the Play button
3. Wait for build to complete

### Expected First Launch

On first launch, you should see:
- Home screen with "No Patients" empty state
- Ability to add a new patient
- Settings tab with configuration options

## Troubleshooting

### Build Errors

**Error: "Cannot find type 'Patient' in scope"**
- Solution: Make sure all Core Data model files are added to the target
- Check: Target Membership checkbox is enabled for model files

**Error: "No such module 'Speech'"**
- Solution: The Speech framework is available on iOS, not in Mac Catalyst
- Make sure you're building for iOS simulator or device

**Error: Missing privacy descriptions**
- Solution: Add the required keys to Info.plist (see Step 3)

### Runtime Issues

**Crash on Core Data save**
- Check that the Core Data model matches the Swift entity classes
- Verify entity names are correct (case-sensitive)

**Speech recognition not working**
- On simulator: Speech recognition has limitations
- On device: Ensure microphone permission is granted
- Check Settings → Privacy → Microphone → SLP Notes

**Authentication not working**
- Face ID requires a physical device
- On simulator: Use simulated Face ID (Features → Face ID → Enrolled)

## Testing the App

### Test Flow 1: Create Patient and Session

1. Launch app
2. Tap **+ New Patient**
3. Enter patient details
4. Tap **Save**
5. Select the patient
6. Tap **Start New Session**
7. Choose note format (SOAP)
8. Record or type transcript
9. Tap **Generate Notes**
10. Review and edit generated note
11. Export to PDF

### Test Flow 2: Settings Configuration

1. Go to Settings tab
2. Enter your name and credentials
3. Set default note format
4. Enable app lock
5. Test Face ID authentication

## Next Steps

### Customization

- Edit `NoteTemplates.json` to customize note generation
- Modify `NoteGeneratorService.swift` to adjust keyword detection
- Update UI colors in Views to match your brand

### Additional Features

To add the features mentioned in "Future Scope":
1. **Core ML Integration**: Add a .mlmodel file for better note generation
2. **iCloud Sync**: Add CloudKit capability and modify PersistenceController
3. **Apple Watch**: Create a new watchOS target

## Support

If you encounter issues:
1. Check Xcode console for error messages
2. Verify all files are added to the target
3. Clean build folder (⌘⇧K) and rebuild
4. Check Info.plist permissions

## File Checklist

Make sure all these files are in your project:

### App (1 file)
- [x] SLPNoteAppApp.swift

### Models (4 items)
- [x] Patient.swift
- [x] Session.swift
- [x] PersistenceController.swift
- [x] SLPNoteApp.xcdatamodeld/

### Services (5 files)
- [x] AudioRecorderService.swift
- [x] AuthenticationService.swift
- [x] NoteGeneratorService.swift
- [x] PDFExportService.swift
- [x] SpeechRecognitionService.swift

### Views (5 files)
- [x] HomeView.swift
- [x] NoteReviewView.swift
- [x] PatientProfileView.swift
- [x] SessionView.swift
- [x] SettingsView.swift

### ViewModels (3 files)
- [x] HomeViewModel.swift
- [x] NoteViewModel.swift
- [x] SessionViewModel.swift

### Resources (1 file)
- [x] NoteTemplates.json

### Configuration (2 files)
- [x] Info.plist
- [x] README.md (documentation)

**Total: 22 files**

---

Happy coding! 🎉
