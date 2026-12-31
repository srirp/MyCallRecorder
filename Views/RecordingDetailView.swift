import SwiftUI
import SwiftData
import AVFoundation

struct RecordingDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var recording: Recording

    @State private var player: AVAudioPlayer?
    @State private var isPlaying = false
    @State private var playbackError: String?
    @State private var playerDelegate = PlayerDelegate()

    var body: some View {
        Form {
            Section("Recording") {
                TextField("Title", text: $recording.title)
                TextField("Contact name", text: $recording.contactName)
                TextField("Phone number", text: $recording.phoneNumber)
                Picker("Call type", selection: $recording.callType) {
                    Text("Unknown").tag("Unknown")
                    Text("Incoming").tag("Incoming")
                    Text("Outgoing").tag("Outgoing")
                }
                DatePicker("Date", selection: $recording.recordedAt)
                LabeledContent("Duration", value: recording.duration.formattedDuration)
            }

            Section("Playback") {
                Button {
                    togglePlayback()
                } label: {
                    Label(isPlaying ? "Pause" : "Play recording",
                          systemImage: isPlaying ? "pause.fill" : "play.fill")
                }
                .disabled(player == nil && !fileExists)

                if !fileExists {
                    Text("The audio file could not be found.")
                        .foregroundStyle(.red)
                }
            }

            Section("Notes") {
                TextField("Add notes about this call", text: $recording.notes, axis: .vertical)
                    .lineLimit(3...8)
            }
        }
        .navigationTitle("Recording details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { playerDelegate.onFinish = { isPlaying = false } }
        .onDisappear {
            player?.stop()
            isPlaying = false
        }
        .alert("Playback problem", isPresented: Binding(
            get: { playbackError != nil },
            set: { if !$0 { playbackError = nil } }
        )) {
            Button("OK", role: .cancel) { playbackError = nil }
        } message: {
            Text(playbackError ?? "")
        }
    }

    private var fileExists: Bool {
        FileManager.default.fileExists(atPath: RecordingStore.url(for: recording.audioFilename).path)
    }

    private func togglePlayback() {
        do {
            if player == nil {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playback, mode: .default)
                try session.setActive(true)

                let newPlayer = try AVAudioPlayer(contentsOf: RecordingStore.url(for: recording.audioFilename))
                newPlayer.delegate = playerDelegate
                newPlayer.prepareToPlay()
                player = newPlayer
            }
            guard let player else { return }
            if player.isPlaying {
                player.pause()
                isPlaying = false
            } else {
                player.play()
                isPlaying = true
            }
        } catch {
            playbackError = error.localizedDescription
        }
    }
}

private final class PlayerDelegate: NSObject, AVAudioPlayerDelegate {
    var onFinish: (() -> Void)?

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in self?.onFinish?() }
    }
}
