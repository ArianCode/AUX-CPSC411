import SwiftUI

// My Rankings: SwiftUI version of SongListViewController (a List replaces the UITableView)
struct SongListView: View {
    @EnvironmentObject var store: SongStore

    var body: some View {
        let ranked = store.ranked

        List {
            Text("Your collection, highest rated first. Tap a song to see more.")
                .font(.subheadline)
                .foregroundColor(Theme.ink)
                .listRowBackground(Theme.background)
                .listRowSeparator(.hidden)

            ForEach(ranked) { song in
                let position = (ranked.firstIndex { $0.id == song.id } ?? 0) + 1

                NavigationLink {
                    SongDetailView(songID: song.id)
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "music.note.list")
                            .foregroundColor(Theme.accent)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(position).  \(song.title)")
                                .foregroundColor(Theme.ink)
                            Text("\(song.artist) · \(String(format: "%.1f", song.rating))/10")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .listRowBackground(Theme.background)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .auxScreen()
        .navigationTitle("My Rankings")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SongFormView(song: nil)
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("listAddSong")
            }
        }
    }
}

#Preview {
    NavigationStack {
        SongListView()
    }
    .environmentObject(SongStore())
}
