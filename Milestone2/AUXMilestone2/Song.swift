import Foundation

struct Song: Identifiable {
    let id: UUID
    var title: String
    var artist: String
    var album: String
    var rating: Double
    var notes: String

    init(id: UUID = UUID(), title: String, artist: String, album: String,
         rating: Double, notes: String = "") {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.rating = rating
        self.notes = notes
    }
}

/// Same in-memory sample data as Milestone 1; relaunching resets the collection.
/// ObservableObject + @Published make every SwiftUI screen redraw when a song is saved.
class SongStore: ObservableObject {
    @Published var songs: [Song] = [
        Song(title: "Ivy", artist: "Frank Ocean", album: "Blonde", rating: 9.4,
             notes: "A favorite for late-night listening. The guitar and vocals make this one stand out."),
        Song(title: "Nights", artist: "Frank Ocean", album: "Blonde", rating: 9.1),
        Song(title: "Redbone", artist: "Childish Gambino", album: "Awaken, My Love!", rating: 8.6),
        Song(title: "Self Control", artist: "Frank Ocean", album: "Blonde", rating: 8.2),
        Song(title: "Sicko Mode", artist: "Travis Scott", album: "Astroworld", rating: 7.8),
        Song(title: "Location", artist: "Khalid", album: "American Teen", rating: 7.1)
    ]

    // Highest rated first
    var ranked: [Song] {
        return songs.sorted { $0.rating > $1.rating }
    }

    func song(id: UUID) -> Song? {
        return songs.first { $0.id == id }
    }

    // Updates an existing song, or adds a new one
    func save(_ song: Song) {
        if let index = songs.firstIndex(where: { $0.id == song.id }) {
            songs[index] = song
        } else {
            songs.append(song)
        }
    }
}
