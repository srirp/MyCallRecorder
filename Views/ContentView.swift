import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Recording.recordedAt, order: .reverse) private var recordings: [Recording]

    @State private var showingImporter = false
    @State private var searchText = ""
    @State private var importError: String?

    private var filteredRecordings: [Recording] {
        guard !searchText.isEmpty else { return recordings }
        return recordings.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.contactName.localizedCaseInsensitiveContains(searchText) ||
            $0.phoneNumber.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        StatCard(title: "Recordings", value: "\(recordings.count)", icon: "waveform")
                        StatCard(title: "Total time", value: totalDuration, icon: "clock")
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                Section("Your recordings") {
                    if filteredRecordings.isEmpty {
                        ContentUnavailableView(
                            searchText.isEmpty ? "No recordings yet" : "No matching recordings",
                            systemImage: "waveform",
                            description: Text(searchText.isEmpty
                                ? "Import an audio recording to get started."
                                : "Try another name or phone number.")
                        )
                    } else {
                        ForEach(filteredRecordings) { recording in
                            NavigationLink {
                                RecordingDetailView(recording: recording)
                            } label: {
                                RecordingRow(recording: recording)
                            }
                        }
                        .onDelete(perform: deleteRecordings)
                    }
                }
            }
            .navigationTitle("MyCall Recorder")
            .searchable(text: $searchText, prompt: "Search recordings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingImporter = true
                    } label: {
                        Label("Import", systemImage: "plus")
                    }
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.audio, .mpeg4Audio, .mp3, .wav, .aiff],
                allowsMultipleSelection: true,
                onCompletion: handleImport
            )
            .alert("Import problem", isPresented: Binding(
                get: { importError != nil },
                set: { if !$0 { importError = nil } }
            )) {
                Button("OK", role: .cancel) { importError = nil }
            } message: {
                Text(importError ?? "Please try again.")
            }
        }
    }

    private var totalDuration: String {
        let seconds = recordings.reduce(0) { $0 + $1.duration }
        let minutes = Int(seconds / 60)
        return minutes < 60 ? "\(minutes)m" : "\(minutes / 60)h \(minutes % 60)m"
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        let urls: [URL]
        do {
            urls = try result.get()
        } catch {
            importError = error.localizedDescription
            return
        }

        var copiedFilenames: [String] = []
        var failures: [String] = []

        for url in urls {
            do {
                let imported = try RecordingStore.importAudio(from: url)
                copiedFilenames.append(imported.filename)
                modelContext.insert(Recording(
                    title: url.deletingPathExtension().lastPathComponent,
                    duration: imported.duration,
                    audioFilename: imported.filename
                ))
            } catch {
                failures.append("\(url.lastPathComponent): \(error.localizedDescription)")
            }
        }

        do {
            try modelContext.save()
        } catch {
            // Nothing was persisted, so remove the copied files to avoid orphans.
            for filename in copiedFilenames { try? RecordingStore.delete(filename) }
            modelContext.rollback()
            failures.append("Could not save: \(error.localizedDescription)")
        }

        if !failures.isEmpty {
            importError = failures.joined(separator: "\n")
        }
    }

    private func deleteRecordings(at offsets: IndexSet) {
        for index in offsets {
            let item = filteredRecordings[index]
            do { try RecordingStore.delete(item.audioFilename) }
            catch { importError = "Could not delete audio file: \(error.localizedDescription)" }
            modelContext.delete(item)
        }
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 4)
    }
}

private struct RecordingRow: View {
    let recording: Recording

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "waveform")
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 42, height: 42)
                .background(.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 4) {
                Text(recording.contactName.isEmpty ? recording.title : recording.contactName)
                    .font(.headline)
                    .lineLimit(1)
                Text(recording.recordedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(recording.duration.formattedDuration)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 3)
    }
}
