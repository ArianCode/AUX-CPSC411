import SwiftUI

// A song's page: preview, your score vs. everyone's, and buttons to rank or queue it
struct SongDetailView: View {
    @EnvironmentObject var store: MusicStore
    @EnvironmentObject var preview: PreviewPlayer
    let track: Track

    @State private var showRanking = false
    @State private var isRemoving = false

    var body: some View {
        let mine = store.ranking(for: track)
        let everyone = store.stat(for: track)

        ScrollView {
            VStack(spacing: 20) {
                PlayableArtwork(track: track, size: 240)
                    .padding(.top)

                VStack(spacing: 4) {
                    Text(track.title)
                        .font(.largeTitle)
                        .bold()
                        .multilineTextAlignment(.center)
                    Text(track.artist)
                        .font(.title3)
                        .foregroundColor(.auxMuted)
                    Text([track.album ?? "", track.genre ?? ""].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.subheadline)
                        .foregroundColor(.auxMuted)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 36) {
                    if let mine = mine {
                        ScoreColumn(label: "YOU", score: mine.score)
                    }
                    if let everyone = everyone {
                        ScoreColumn(label: "AUX", score: everyone.averageScore)
                        VStack(alignment: .trailing, spacing: 0) {
                            Text("LISTENERS")
                                .font(.caption2)
                                .bold()
                                .foregroundColor(.auxMuted)
                            Text("\(everyone.listeners)")
                                .font(.title3)
                                .bold()
                        }
                    }
                    if mine == nil && everyone == nil {
                        Text("No one on AUX has ranked this yet.")
                            .foregroundColor(.auxMuted)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(16)

                PrimaryButton(title: mine == nil ? "Rank it" : "Re-rank it") {
                    showRanking = true
                }

                if mine == nil {
                    if store.isQueued(track) {
                        Text("In your rank queue ✓")
                            .bold()
                            .foregroundColor(.auxGreen)
                    } else {
                        SecondaryButton(title: "Add to rank queue") {
                            store.addToQueue(track)
                        }
                    }
                } else if let mine = mine {
                    SecondaryButton(title: isRemoving ? "Removing..." : "Remove from my rankings") {
                        Task {
                            isRemoving = true
                            await store.remove(mine)
                            isRemoving = false
                        }
                    }
                }

                AppleMusicCredit()
            }
            .padding()
        }
        .background(Color.auxPaper)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showRanking) {
            CompareView(track: track)
        }
        .task {
            // Load everyone's numbers for songs AUX already knows
            if let id = track.songId ?? store.ranking(for: track)?.song.id {
                await store.loadStats(for: [id])
            }
        }
        .onDisappear {
            preview.stop()
        }
    }
}
