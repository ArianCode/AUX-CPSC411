import SwiftUI

// Add (opens from the floating + button): search Apple Music or import a playlist
struct AddView: View {
    @EnvironmentObject var store: MusicStore
    @Environment(\.dismiss) var dismiss

    @State private var searchText = ""
    @State private var results: [Track] = []
    @State private var isSearching = false

    @State private var playlistLink = ""
    @State private var isImporting = false
    @State private var importMessage = ""

    var body: some View {
        NavigationStack {
            List {
                if searchText.isEmpty {
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            TextField("Paste an Apple Music or Spotify playlist link", text: $playlistLink)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(12)
                                .background(Color.auxSoft)
                                .cornerRadius(12)
                            PrimaryButton(title: "Add every song to my queue", isWorking: isImporting) {
                                Task {
                                    await importPlaylist()
                                }
                            }
                            .buttonStyle(.borderless)
                            .disabled(playlistLink.isEmpty)
                            if !importMessage.isEmpty {
                                Text(importMessage)
                                    .font(.subheadline)
                                    .foregroundColor(.auxMuted)
                            }
                        }
                        .auxRow()
                    } header: {
                        SectionHeading(title: "Import a playlist")
                    }
                }

                Section {
                    if isSearching {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .auxRow()
                    }
                    if searchText.isEmpty {
                        Text("Search above, then tap + to queue a song for ranking.")
                            .foregroundColor(.auxMuted)
                            .auxRow()
                    }
                    ForEach(results) { track in
                        HStack {
                            TrackRow(track: track)
                            Spacer()
                            QueueButton(track: track)
                        }
                        .auxRow()
                    }
                } header: {
                    SectionHeading(title: "Search Apple Music")
                }
            }
            .auxList()
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search songs to add...")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Eyebrow(text: "\(store.queue.count) in queue")
                        Text("Add songs")
                            .font(displayFont(20))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .bold()
                    .foregroundColor(.auxAccent)
                }
            }
            .task(id: searchText) {
                await search()
            }
        }
    }

    func search() async {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        if query.count < 2 {
            results = []
            return
        }
        try? await Task.sleep(nanoseconds: 400_000_000)
        if Task.isCancelled {
            return
        }
        isSearching = true
        results = (try? await APIClient.shared.search(query).results) ?? []
        isSearching = false
    }

    func importPlaylist() async {
        isImporting = true
        importMessage = ""
        do {
            let playlist = try await APIClient.shared.importPlaylist(link: playlistLink.trimmingCharacters(in: .whitespaces))
            let before = store.queue.count
            for track in playlist.tracks {
                store.addToQueue(track)
            }
            importMessage = "Added \(store.queue.count - before) songs from \"\(playlist.name)\" to your queue."
            playlistLink = ""
        } catch {
            importMessage = error.localizedDescription
        }
        isImporting = false
    }
}
