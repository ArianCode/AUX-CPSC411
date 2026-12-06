import Foundation

// One function per server endpoint the app uses.
extension APIClient {

    // MARK: - Accounts

    func login(identifier: String, password: String) async throws -> AuthResponse {
        return try await send("/auth/login", method: "POST", body: ["identifier": identifier, "password": password])
    }

    func signup(email: String, username: String, password: String) async throws -> AuthResponse {
        return try await send("/auth/signup", method: "POST", body: ["email": email, "username": username, "password": password])
    }

    func me() async throws -> User {
        return try await get("/me")
    }

    // MARK: - Apple Music (through the AUX server)

    // GET /songs/search?q=  -> Apple Music catalog search
    func search(_ query: String) async throws -> SearchResponse {
        return try await get("/songs/search?q=" + urlEncode(query))
    }

    // GET /charts?genre=  -> Apple Music's most-played songs right now
    func appleCharts(genreID: String?) async throws -> ChartsResponse {
        if let genreID = genreID {
            return try await get("/charts?genre=" + genreID)
        }
        return try await get("/charts")
    }

    // GET /songs/preview  -> the 30-second Apple Music clip for a song (or null)
    func previewURL(for track: Track) async throws -> String? {
        var params: [String] = []
        if track.source == "apple" {
            params.append("source=apple&externalId=" + urlEncode(track.externalId))
        }
        if let isrc = track.isrc {
            params.append("isrc=" + urlEncode(isrc))
        }
        if params.isEmpty {
            return nil
        }
        let response: PreviewResponse = try await get("/songs/preview?" + params.joined(separator: "&"))
        return response.url
    }

    // POST /songs/resolve  -> saves an Apple Music song in the AUX database and returns its AUX id
    func resolve(_ track: Track) async throws -> String {
        let response: ResolveResponse = try await send("/songs/resolve", method: "POST", body: ["source": track.source, "externalId": track.externalId])
        return response.id
    }

    // POST /playlists/import  -> reads an Apple Music or Spotify playlist link
    func importPlaylist(link: String) async throws -> PlaylistImport {
        return try await send("/playlists/import", method: "POST", body: ["url": link])
    }

    // MARK: - Your rankings

    func rankings() async throws -> RankingsResponse {
        return try await get("/me/rankings")
    }

    // PUT /me/rankings/:songId { sentiment, position }  -> the server re-spreads the scores
    func place(songID: String, sentiment: Sentiment, position: Int) async throws -> RankingsResponse {
        return try await send("/me/rankings/" + songID, method: "PUT", body: ["sentiment": sentiment.rawValue, "position": position])
    }

    func removeRanking(songID: String) async throws -> RankingsResponse {
        return try await send("/me/rankings/" + songID, method: "DELETE", body: nil)
    }

    // MARK: - Everyone on AUX

    // GET /charts/community  -> the Hot 100
    func communityChart(genreKey: String?) async throws -> CommunityResponse {
        var path = "/charts/community?limit=100"
        if let genreKey = genreKey {
            path += "&genre=" + genreKey
        }
        return try await get(path)
    }

    // GET /charts/community/songs?ids=  -> listeners and average score per song (60 ids at most)
    func songStats(ids: [String]) async throws -> StatsResponse {
        let list = ids.map { urlEncode($0) }.joined(separator: ",")
        return try await get("/charts/community/songs?ids=" + list)
    }
}
