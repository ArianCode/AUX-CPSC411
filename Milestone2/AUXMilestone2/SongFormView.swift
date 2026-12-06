import SwiftUI

// Add Song / Edit Song: SwiftUI version of SongFormViewController.
// Pass nil to add a new song, or a song to edit it.
struct SongFormView: View {
    @EnvironmentObject var store: SongStore
    @Environment(\.dismiss) var dismiss

    let song: Song?

    // Each field is @State, so typing and sliding update the screen right away
    @State private var title = ""
    @State private var artist = ""
    @State private var album = ""
    @State private var rating = 7.0
    @State private var notes = ""
    @State private var didLoad = false
    @State private var showMissingDetails = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Log a listen")
                    .font(.title)
                    .bold()
                Text("Give a song a place in your collection.")
                    .font(.subheadline)

                field("Song title", text: $title, id: "songTitle")
                field("Artist", text: $artist, id: "songArtist")
                field("Album (optional)", text: $album, id: "songAlbum")

                Text("Your rating: \(String(format: "%.1f", rating)) / 10")
                    .font(.headline)
                Slider(value: $rating, in: 0...10)
                    .accessibilityLabel("Your rating")

                Text("Listening notes (optional)")
                    .font(.headline)
                TextEditor(text: $notes)
                    .frame(height: 100)
                    .scrollContentBackground(.hidden)
                    .background(Color.white)
                    .cornerRadius(8)
                    .accessibilityLabel("Listening notes")

                Button {
                    save()
                } label: {
                    FilledButtonLabel(title: "Save Song")
                }
                .accessibilityIdentifier("saveSong")
            }
            .foregroundColor(Theme.ink)
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .auxScreen()
        .navigationTitle(song == nil ? "Add Song" : "Edit Song")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Add song details", isPresented: $showMissingDetails) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Enter a song title and artist before saving.")
        }
        .onAppear {
            // When editing, fill the form with the song's current values (only the first time)
            if let song = song, !didLoad {
                title = song.title
                artist = song.artist
                album = song.album
                rating = song.rating
                notes = song.notes
            }
            didLoad = true
        }
    }

    // A label with a text box under it
    func field(_ label: String, text: Binding<String>, id: String) -> some View {
        return VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.headline)
            TextField(label, text: text)
                .padding(10)
                .background(Color.white)
                .cornerRadius(8)
                .accessibilityIdentifier(id)
        }
    }

    func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanArtist = artist.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanTitle.isEmpty || cleanArtist.isEmpty {
            showMissingDetails = true
            return
        }
        store.save(Song(id: song?.id ?? UUID(),
                        title: cleanTitle,
                        artist: cleanArtist,
                        album: album,
                        rating: (rating * 10).rounded() / 10,
                        notes: notes))
        dismiss()   // go back, like popViewController in Milestone 1
    }
}

#Preview {
    NavigationStack {
        SongFormView(song: nil)
    }
    .environmentObject(SongStore())
}
