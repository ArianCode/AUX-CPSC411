import Foundation

// Your rankings (saved on the server) and your rank queue (saved on the phone).
@MainActor
class MusicStore: ObservableObject {
    @Published var rankings: [RankedSong] = []          // best first, from the server
    @Published var queue: [Track] = []                  // songs waiting to be ranked
    @Published var stats: [String: SongStat] = [:]      // AUX song id -> everyone's numbers
    @Published var isLoading = false
    @Published var errorMessage: String? = nil

    private let api = APIClient.shared
    private let queueKey = "aux.queue"

    init() {
        loadQueue()
    }

    // MARK: - Loading

    func refresh() async {
        isLoading = true
        do {
            rankings = try await api.rankings().rankings
            errorMessage = nil
            await loadStats(for: rankings.map { $0.song.id })
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // Asks the server how everyone ranks these songs, 60 at a time
    func loadStats(for ids: [String]) async {
        var start = 0
        while start < ids.count {
            let end = min(start + 60, ids.count)
            let chunk = Array(ids[start..<end])
            if let response = try? await api.songStats(ids: chunk) {
                for stat in response.stats {
                    stats[stat.songId] = stat
                }
            }
            start = end
        }
    }

    func clear() {
        rankings = []
        stats = [:]
    }

    // MARK: - Looking things up

    func ranking(for track: Track) -> RankedSong? {
        return rankings.first { ranked in
            ranked.song.source == track.source && ranked.song.externalId == track.externalId
        }
    }

    // Your songs in one box, best first
    func band(_ sentiment: Sentiment) -> [RankedSong] {
        let inBox = rankings.filter { $0.sentiment == sentiment }
        return inBox.sorted { $0.position < $1.position }
    }

    func stat(for track: Track) -> SongStat? {
        guard let id = track.songId ?? ranking(for: track)?.song.id else {
            return nil
        }
        return stats[id]
    }

    // MARK: - Ranking

    // Saves a song into seat `position` of its box. The server re-spreads every score.
    func place(_ track: Track, sentiment: Sentiment, position: Int) async throws {
        var songID = track.songId
        if songID == nil {
            songID = try await api.resolve(track)
        }
        guard let id = songID else {
            return
        }
        rankings = try await api.place(songID: id, sentiment: sentiment, position: position).rankings
        removeFromQueue(track)
        await loadStats(for: [id])
    }

    func remove(_ ranked: RankedSong) async {
        do {
            rankings = try await api.removeRanking(songID: ranked.song.id).rankings
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Queue (kept on the phone with UserDefaults)

    func isQueued(_ track: Track) -> Bool {
        return queue.contains { $0.id == track.id }
    }

    func addToQueue(_ track: Track) {
        if !isQueued(track) && ranking(for: track) == nil {
            queue.append(track)
            saveQueue()
        }
    }

    func removeFromQueue(_ track: Track) {
        queue.removeAll { $0.id == track.id }
        saveQueue()
    }

    private func saveQueue() {
        if let data = try? JSONEncoder().encode(queue) {
            UserDefaults.standard.set(data, forKey: queueKey)
        }
    }

    private func loadQueue() {
        if let data = UserDefaults.standard.data(forKey: queueKey),
           let saved = try? JSONDecoder().decode([Track].self, from: data) {
            queue = saved
        }
    }
}
