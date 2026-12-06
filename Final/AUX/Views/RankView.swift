import SwiftUI

// Rank: your queue of songs waiting to be ranked
struct RankView: View {
    @EnvironmentObject var store: MusicStore
    @State private var trackToRank: Track? = nil

    var body: some View {
        NavigationStack {
            List {
                if let first = store.queue.first {
                    // Dark "Up next" card
                    VStack(alignment: .leading, spacing: 16) {
                        Eyebrow(text: "Up next", color: .auxGold)
                        HStack(spacing: 16) {
                            PlayableArtwork(track: first, size: 96)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(first.title)
                                    .font(displayFont(24))
                                    .foregroundColor(.white)
                                Text(first.artist)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                        PrimaryButton(title: "Rank it") {
                            trackToRank = first
                        }
                        .buttonStyle(.borderless)
                        Button("Haven't heard it · remove") {
                            store.removeFromQueue(first)
                        }
                        .buttonStyle(.borderless)
                        .font(.subheadline.bold())
                        .foregroundColor(.auxGold)
                        .frame(maxWidth: .infinity)
                    }
                    .padding(20)
                    .background(Color.auxInk)
                    .cornerRadius(20)
                    .auxRow()
                } else {
                    Text("Your queue is empty. Tap + to add songs, or queue them from Discover.")
                        .foregroundColor(.auxMuted)
                        .auxRow()
                }

                if store.queue.count > 1 {
                    Section {
                        ForEach(Array(store.queue.dropFirst())) { track in
                            HStack {
                                TrackRow(track: track)
                                Spacer()
                                Button("Rank") {
                                    trackToRank = track
                                }
                                .font(.subheadline.bold())
                                .foregroundColor(.auxInk)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(Color.auxSoft))
                                .buttonStyle(.borderless)
                                Button {
                                    store.removeFromQueue(track)
                                } label: {
                                    Image(systemName: "xmark")
                                        .foregroundColor(.auxMuted)
                                }
                                .buttonStyle(.borderless)
                                .padding(.leading, 8)
                            }
                            .auxRow()
                        }
                    } header: {
                        SectionHeading(title: "In your queue", note: "\(store.queue.count - 1) more")
                    }
                }
            }
            .auxList()
            .auxHeader("\(store.queue.count) to rank", "Rank")
            .sheet(item: $trackToRank) { track in
                CompareView(track: track)
            }
        }
    }
}
