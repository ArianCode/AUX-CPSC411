import SwiftUI
import AVFoundation

// 30-second Apple Music previews.
//   - The AUX server finds the clip's link (GET /songs/preview); AVPlayer streams it.
//   - Only ONE preview plays at a time: starting a new one stops the old one.
//   - Links are remembered, so a second tap plays right away.
//   - A "ticket" number makes sure a slow answer can't start a song you already moved past.

enum PreviewStatus {
    case idle
    case loading
    case playing
    case paused
    case unavailable
}

@MainActor
class PreviewPlayer: ObservableObject {
    @Published var currentID: String? = nil
    @Published var status: PreviewStatus = .idle
    @Published var progress: Double = 0      // 0.0 to 1.0

    private var player: AVPlayer? = nil
    private var timer: Timer? = nil
    private var savedLinks: [String: String] = [:]   // track id -> link ("" = Apple has none)
    private var ticket = 0

    func statusOf(_ track: Track) -> PreviewStatus {
        if track.id == currentID {
            return status
        }
        if savedLinks[track.id] == "" {
            return .unavailable
        }
        return .idle
    }

    func toggle(_ track: Track) {
        // Same song: pause or resume
        if track.id == currentID {
            if status == .loading {
                return
            }
            if status == .playing {
                player?.pause()
                status = .paused
                return
            }
            if status == .paused {
                player?.play()
                status = .playing
                return
            }
        }

        // New song: stop the old one first
        stop()
        let myTicket = ticket
        currentID = track.id

        if let link = savedLinks[track.id] {
            start(link)
            return
        }

        status = .loading
        Task {
            let link = (try? await APIClient.shared.previewURL(for: track)) ?? nil
            savedLinks[track.id] = link ?? ""
            // You tapped something else while we waited: ignore this answer
            if myTicket == ticket {
                start(link ?? "")
            }
        }
    }

    func stop() {
        ticket += 1
        player?.pause()
        player = nil
        timer?.invalidate()
        timer = nil
        currentID = nil
        status = .idle
        progress = 0
    }

    private func start(_ link: String) {
        guard let url = URL(string: link), !link.isEmpty else {
            status = .unavailable
            return
        }
        player = AVPlayer(url: url)
        player?.play()
        status = .playing
        progress = 0

        // Move the progress bar four times a second
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { _ in
            Task { @MainActor in
                self.updateProgress()
            }
        }
    }

    private func updateProgress() {
        guard let player = player, status == .playing else {
            return
        }
        let seconds = player.currentTime().seconds
        if !seconds.isFinite {
            return
        }
        progress = min(seconds / 30.0, 1.0)
        if progress >= 1.0 {
            stop()
        }
    }
}
