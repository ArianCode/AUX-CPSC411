import SwiftUI

// Discover: search Apple Music, your hottest takes vs. AUX, and what's trending on Apple Music
struct DiscoverView: View {
    @EnvironmentObject var store: MusicStore

    @State private var searchText = ""
    @State private var results: [Track] = []
    @State private var isSearching = false
    @State private var searchError = ""

    @State private var showAllTakes = false

    // Apple Music chart genres and their Apple genre ids
    let chartLabels = ["All", "Pop", "Hip-Hop", "R&B", "Alternative", "Country", "Latin", "K-Pop", "Rock", "Dance"]
    let chartIDs = ["", "14", "18", "15", "20", "6", "12", "51", "21", "17"]
    @State private var chartGenre = 0
    @State private var trending: [Track] = []

    // Your hottest takes: biggest gaps between your score and everyone's
    var takes: [(ranked: RankedSong, aux: SongStat)] {
        var result: [(ranked: RankedSong, aux: SongStat)] = []
        for ranked in store.rankings {
            // Your own ranking is part of the average, so 1 listener means it's only you
            if let stat = store.stats[ranked.song.id], stat.listeners > 1 {
                result.append((ranked: ranked, aux: stat))
            }
        }
        return result.sorted { first, second in
            abs(first.ranked.score - first.aux.averageScore) > abs(second.ranked.score - second.aux.averageScore)
        }
    }

    var body: some View {
        let allTakes = takes
        let shownCount = showAllTakes ? allTakes.count : min(3, allTakes.count)

        NavigationStack {
            List {
                if !searchText.isEmpty {
                    // MARK: Search results
                    Section {
                        if isSearching {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .auxRow()
                        }
                        if !searchError.isEmpty {
                            Text(searchError)
                                .foregroundColor(.auxAccent)
                                .auxRow()
                        }
                        ForEach(results) { track in
                            HStack {
                                TrackRow(track: track, subtitle: track.artist + " · " + (track.album ?? ""))
                                Spacer()
                                QueueButton(track: track)
                            }
                            .opensSongPage(track)
                            .auxRow()
                        }
                    } header: {
                        SectionHeading(title: "Apple Music")
                    }
                } else {
                    // MARK: Intro card
                    VStack(alignment: .leading, spacing: 10) {
                        Eyebrow(text: "How you compare", color: .auxGold)
                        Text("Your score. Everyone's score.")
                            .font(displayFont(24))
                            .foregroundColor(.white)
                        Text("Search any song to see where AUX lands on it, and where you do.")
                            .foregroundColor(.white.opacity(0.75))
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.auxInk)
                    .cornerRadius(20)
                    .auxRow()

                    // MARK: Hottest takes
                    Section {
                        if allTakes.isEmpty {
                            Text("Rank songs other people have ranked to see where you disagree.")
                                .foregroundColor(.auxMuted)
                                .auxRow()
                        }
                        ForEach(0..<shownCount, id: \.self) { i in
                            let take = allTakes[i]
                            let track = take.ranked.song.track
                            let gap = take.ranked.score - take.aux.averageScore
                            HStack {
                                TrackRow(track: track, subtitle: gapText(gap) + " · " + track.artist)
                                Spacer()
                                ScoreColumn(label: "YOU", score: take.ranked.score)
                                ScoreColumn(label: "AUX", score: take.aux.averageScore)
                            }
                            .opensSongPage(track)
                            .auxRow()
                        }
                        if allTakes.count > 3 {
                            Button(showAllTakes ? "Show less" : "Show \(allTakes.count - 3) more") {
                                showAllTakes.toggle()
                            }
                            .font(.subheadline.bold())
                            .foregroundColor(.auxAccent)
                            .auxRow()
                        }
                    } header: {
                        SectionHeading(title: "Your hottest takes", note: "vs. AUX")
                    }

                    // MARK: Trending on Apple Music
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(0..<chartLabels.count, id: \.self) { i in
                                    ChipButton(title: chartLabels[i], isSelected: chartGenre == i) {
                                        chartGenre = i
                                    }
                                }
                            }
                        }
                        .auxRow()
                        ForEach(trending) { track in
                            HStack {
                                TrackRow(track: track)
                                Spacer()
                                QueueButton(track: track)
                            }
                            .opensSongPage(track)
                            .auxRow()
                        }
                    } header: {
                        SectionHeading(title: "Trending on Apple Music")
                    }

                    AppleMusicCredit()
                        .auxRow()
                }
            }
            .auxList()
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search any song or artist...")
            .auxHeader("You vs. AUX", "Discover")
            .task(id: searchText) {
                await search()
            }
            .task(id: chartGenre) {
                await loadTrending()
            }
        }
    }

    func gapText(_ gap: Double) -> String {
        if gap > 0 {
            return "+" + formatScore(gap) + " above AUX"
        }
        return formatScore(abs(gap)) + " below AUX"
    }

    func search() async {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        if query.count < 2 {
            results = []
            return
        }
        // Wait until typing pauses, so we don't search on every letter
        try? await Task.sleep(nanoseconds: 400_000_000)
        if Task.isCancelled {
            return
        }
        isSearching = true
        searchError = ""
        do {
            results = try await APIClient.shared.search(query).results
        } catch {
            if !Task.isCancelled {
                searchError = error.localizedDescription
            }
        }
        isSearching = false
    }

    func loadTrending() async {
        let id = chartIDs[chartGenre]
        do {
            trending = try await APIClient.shared.appleCharts(genreID: id.isEmpty ? nil : id).songs
        } catch {
            trending = []
        }
    }
}

// Small button that adds a song to the Rank queue (or shows your score if it's ranked)
struct QueueButton: View {
    @EnvironmentObject var store: MusicStore
    let track: Track

    var body: some View {
        if let mine = store.ranking(for: track) {
            ScoreColumn(label: "YOU", score: mine.score)
        } else if store.isQueued(track) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundColor(.auxGreen)
        } else {
            Button {
                store.addToQueue(track)
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.auxAccent)
            }
            .buttonStyle(.borderless)
        }
    }
}
