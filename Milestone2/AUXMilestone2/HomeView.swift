import SwiftUI

// Home: SwiftUI version of HomeViewController
struct HomeView: View {
    @EnvironmentObject var store: SongStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ArtworkView()

                Text("Your music. Your rankings.")
                    .font(.title)
                    .bold()

                Text("Keep the songs you love in one place. Rate your listens and build a collection that sounds like you.")

                // Updates by itself whenever a song is added, because store is @Published
                Text("\(store.songs.count) songs in your collection")
                    .font(.headline)

                NavigationLink {
                    SongListView()
                } label: {
                    FilledButtonLabel(title: "My Rankings")
                }
                .accessibilityIdentifier("myRankings")

                NavigationLink {
                    SongFormView(song: nil)
                } label: {
                    FilledButtonLabel(title: "Add a Song")
                }
                .accessibilityIdentifier("addSong")

                Text("A personal music journal")
                    .font(.footnote)
            }
            .foregroundColor(Theme.ink)
            .padding(24)
        }
        .auxScreen()
        .navigationTitle("AUX")
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .environmentObject(SongStore())
}
