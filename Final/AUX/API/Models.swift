import Foundation

// The shapes of the JSON the AUX server sends back.
// Codable turns that JSON into these structs automatically.

// How you felt about a song. Each one owns a third of the 0-10 scale.
enum Sentiment: String, Codable, CaseIterable {
    case loved = "LOVED"
    case fine = "FINE"
    case disliked = "DISLIKED"

    var label: String {
        switch self {
        case .loved: return "Loved it"
        case .fine: return "It was fine"
        case .disliked: return "Didn't like it"
        }
    }

    var shortName: String {
        switch self {
        case .loved: return "Loved"
        case .fine: return "Fine"
        case .disliked: return "Disliked"
        }
    }

    var maxScore: Double {
        switch self {
        case .loved: return 10
        case .fine: return 6.66
        case .disliked: return 3.33
        }
    }

    var minScore: Double {
        switch self {
        case .loved: return 6.67
        case .fine: return 3.34
        case .disliked: return 0
        }
    }
}

struct User: Codable {
    let id: String
    let email: String
    let username: String
}

struct AuthResponse: Codable {
    let token: String
    let user: User
}

// A song from Apple Music (search, charts, playlists).
struct Track: Codable, Identifiable, Hashable {
    let source: String          // "apple" for Apple Music
    let externalId: String      // Apple Music's id for the song
    let title: String
    let artist: String
    let album: String?
    let genre: String?
    let artworkUrl: String?
    let isrc: String?
    var songId: String? = nil   // AUX's own id, once anyone has saved the song

    // Stays the same before and after the song gets an AUX id
    var id: String {
        return source + ":" + externalId
    }
}

// A song as it comes back inside rankings and the Hot 100 (it always has an AUX id).
struct SavedSong: Codable {
    let id: String
    let source: String
    let externalId: String
    let title: String
    let artist: String
    let album: String?
    let genre: String?
    let artworkUrl: String?
    let isrc: String?

    var track: Track {
        return Track(source: source, externalId: externalId, title: title, artist: artist,
                     album: album, genre: genre, artworkUrl: artworkUrl, isrc: isrc, songId: id)
    }
}

// One song on your list
struct RankedSong: Codable, Identifiable {
    let sentiment: Sentiment
    let position: Int           // seat inside its box, 0 is the best
    let score: Double
    let song: SavedSong

    var id: String {
        return song.id
    }
}

struct RankingsResponse: Codable {
    let rankings: [RankedSong]
}

struct SearchResponse: Codable {
    let results: [Track]
}

struct ChartsResponse: Codable {
    let songs: [Track]
}

struct CommunityEntry: Codable, Identifiable {
    let song: SavedSong
    let listeners: Int
    let averageScore: Double
    let chartScore: Double

    var id: String {
        return song.id
    }
}

struct CommunityResponse: Codable {
    let entries: [CommunityEntry]
}

struct SongStat: Codable {
    let songId: String
    let listeners: Int
    let averageScore: Double
}

struct StatsResponse: Codable {
    let stats: [SongStat]
}

struct PreviewResponse: Codable {
    let url: String?
}

struct ResolveResponse: Codable {
    let id: String
}

struct PlaylistImport: Codable {
    let name: String
    let tracks: [Track]
}
