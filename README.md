# MyCall Recorder MVP

A personal SwiftUI iOS app for importing and managing audio recordings.

## Important scope
This MVP does **not** record, intercept, or automatically detect native Jio cellular calls. iOS does not expose a supported third-party API for capturing Phone-app cellular audio. Use Apple's supported recording workflow where available, with participant notification and consent, then import the resulting audio file.

## Requirements
- Xcode 15 or later
- iOS 17 or later
- iPhone 14 or compatible iOS Simulator

## Create the Xcode project
1. Open Xcode and choose **File → New → Project → iOS → App**.
2. Product Name: `MyCallRecorder`
3. Interface: **SwiftUI**
4. Language: **Swift**
5. Minimum deployment target: **iOS 17.0**
6. Create the project.
7. Replace the generated `MyCallRecorderApp.swift` with the supplied file.
8. Add the `Models`, `Services`, and `Views` folders and their Swift files to the app target. Ensure **Copy items if needed** and the app target are selected.
9. Build and run on the iPhone 14.

## MVP features
- Import one or more audio files through the iOS file picker.
- Keep a private app-managed copy in Documents/MyCallRecordings.
- Store recording metadata using SwiftData.
- Search by title, contact name, and phone number.
- Play and pause imported audio.
- Edit basic metadata and notes.
- Delete recordings and their audio files.

## Next steps
- Add playback progress and seek controls.
- Add transcription with Apple's Speech framework, checking on-device availability.
- Add optional contact matching.
- Add stronger file protection and export controls.
