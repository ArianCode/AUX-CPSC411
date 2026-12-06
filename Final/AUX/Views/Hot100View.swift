import SwiftUI

// Hot 100: everyone's rankings combined (GET /charts/community)
struct Hot100View: View {
    @EnvironmentObject var store: MusicStore

    // Button names, and the keys the server expects
    let genreLabels = ["All", "Hip-Hop", "R&B", "Pop", "Alternative", "Rock", "Latin", "Country", "Dance", "K-Pop"]
    let genreKeys = ["", "hip-hop", "rnb", "pop", "alternative", "rock", "latin", "country", "dance", "k-pop"]

    @State private var selected = 0
    @State private var entries: [CommunityEntry] = []
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            List {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(0..<genreLabels.count, id: \.self) { i in
                            ChipButton(title: genreLabels[i], isSelected: selected == i) {
                                selected = i
                            }
                        }
                    }
                }
                .auxRow()

                if isLoading && entries.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .auxRow()
                }
                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.auxAccent)
                        .auxRow()
                }
                if !isLoading && errorMessage.isEmpty && entries.isEmpty {
                    Text("No one has ranked songs in this genre yet.")
                        .foregroundColor(.auxMuted)
                        .auxRow()
                }

                ForEach(0..<entries.count, id: \.self) { i in
                    let entry = entries[i]
                    let track = entry.song.track
                    HStack {
                        Text("\(i + 1)")
                            .font(displayFont(22))
                            .foregroundColor(i < 3 ? .auxAccent : .auxMuted)
                            .frame(width: 30)
                        TrackRow(track: track, subtitle: "\(track.artist) · \(entry.listeners) " + (entry.listeners == 1 ? "listener" : "listeners"))
                        Spacer()
                        if let mine = store.ranking(for: track) {
                            ScoreColumn(label: "YOU", score: mine.score)
                        }
                        ScoreColumn(label: "AUX", score: entry.averageScore)
                    }
                    .opensSongPage(track)
                    .auxRow()
                }
            }
            .auxList()
            .refreshable {
                await load()
            }
            .auxHeader("Ranked by AUX", "Hot 100")
            .task(id: selected) {
                await load()
            }
        }
    }

    func load() async {
        isLoading = true
        errorMessage = ""
        let key = genreKeys[selected]
        do {
            entries = try await APIClient.shared.communityChart(genreKey: key.isEmpty ? nil : key).entries
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
