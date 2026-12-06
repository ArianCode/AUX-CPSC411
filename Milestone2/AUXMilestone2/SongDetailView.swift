import SwiftUI

// Song Detail: SwiftUI version of SongDetailViewController
struct SongDetailView: View {
    @EnvironmentObject var store: SongStore
    let songID: UUID

    var body: some View {
        ScrollView {
            // Look the song up each time, so edits show as soon as you come back
            if let song = store.song(id: songID) {
                VStack(alignment: .leading, spacing: 20) {
                    ArtworkView()

                    Text(song.title)
                        .font(.title)
                        .bold()

                    Text(song.artist)
                        .font(.title3)

                    Text("Album: \(song.album.isEmpty ? "Not specified" : song.album)")

                    Text("\(String(format: "%.1f", song.rating)) / 10")
                        .font(.title2)
                        .bold()
                        .foregroundColor(Theme.accent)

                    Text("Listening notes")
                        .font(.headline)

                    Text(song.notes.isEmpty ? "No listening notes yet." : song.notes)

                    NavigationLink {
                        SongFormView(song: song)
                    } label: {
                        FilledButtonLabel(title: "Edit Song")
                    }
                    .accessibilityIdentifier("editSong")
                }
                .foregroundColor(Theme.ink)
                .padding(24)
            }
        }
        .auxScreen()
        .navigationTitle("Song Detail")
    }
}
