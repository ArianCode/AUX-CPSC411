import SwiftUI

// Library: your full ranked list (GET /me/rankings), one section per band
struct LibraryView: View {
    @EnvironmentObject var store: MusicStore

    @State private var searchText = ""
    @State private var filter = "All"
    let filters = ["All", "Loved", "Fine", "Disliked"]

    func shown(in sentiment: Sentiment) -> [RankedSong] {
        if filter != "All" && filter != sentiment.shortName {
            return []
        }
        let box = store.band(sentiment)
        if searchText.isEmpty {
            return box
        }
        return box.filter { ranked in
            ranked.song.title.localizedCaseInsensitiveContains(searchText)
                || ranked.song.artist.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                HStack {
                    ForEach(filters, id: \.self) { name in
                        ChipButton(title: name, isSelected: filter == name) {
                            filter = name
                        }
                    }
                }
                .auxRow()

                if let message = store.errorMessage {
                    Text(message)
                        .foregroundColor(.auxAccent)
                        .auxRow()
                }
                if store.isLoading && store.rankings.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .auxRow()
                }
                if !store.isLoading && store.rankings.isEmpty {
                    Text("You haven't ranked anything yet. Tap + to add songs, then rank them on the Rank tab.")
                        .foregroundColor(.auxMuted)
                        .auxRow()
                }

                ForEach(sentimentOrder, id: \.self) { sentiment in
                    let items = shown(in: sentiment)
                    if !items.isEmpty {
                        Section {
                            ForEach(items) { ranked in
                                HStack {
                                    Text("\(ranked.position + 1)")
                                        .foregroundColor(.auxMuted)
                                        .frame(width: 28)
                                    TrackRow(track: ranked.song.track)
                                    Spacer()
                                    ScoreColumn(label: "SCORE", score: ranked.score)
                                }
                                .opensSongPage(ranked.song.track)
                                .auxRow()
                                .swipeActions {
                                    Button("Remove", role: .destructive) {
                                        Task {
                                            await store.remove(ranked)
                                        }
                                    }
                                }
                            }
                        } header: {
                            BandHeading(title: sentiment.label, note: "\(items.count) " + (items.count == 1 ? "song" : "songs"))
                        }
                    }
                }
            }
            .auxList()
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search your library...")
            .refreshable {
                await store.refresh()
            }
            .auxHeader("\(store.rankings.count) ranked", "Library")
        }
    }
}
