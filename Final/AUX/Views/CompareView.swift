import SwiftUI

// Ranking a song, in three steps:
//   1. Slider: "First, how did it land?"   -> picks the box (Loved / Fine / Disliked)
//   2. Head-to-head: "Which stays on repeat?" -> finds the exact seat inside the box
//   3. Done: shows the score, then saves it to the server (PUT /me/rankings/:songId)
struct CompareView: View {
    @EnvironmentObject var store: MusicStore
    @EnvironmentObject var preview: PreviewPlayer
    @Environment(\.dismiss) var dismiss

    let track: Track

    // Step 1
    @State private var sliderScore = 5.0
    @State private var sentiment: Sentiment? = nil      // nil = still on the slider

    // Step 2: the new song will land somewhere in seats lo ..< hi of bandList
    @State private var bandList: [RankedSong] = []      // your songs in the chosen box, best first
    @State private var lo = 0
    @State private var hi = 0
    @State private var asked = 0                        // picks made so far
    @State private var skipped: [String] = []           // songs you haven't heard

    // Step 3
    @State private var isSaving = false
    @State private var saveError = ""

    // MARK: - The head-to-head math

    // Seats still inside the window whose genre matches the new song
    var openSeats: [Int] {
        var seats: [Int] = []
        let myGenre = genreGroup(track.genre)
        for i in 0..<bandList.count {
            let sameGenre = myGenre.isEmpty || genreGroup(bandList[i].song.genre) == myGenre
            if i >= lo && i < hi && sameGenre {
                seats.append(i)
            }
        }
        return seats
    }

    // Which song to ask about next. nil = done asking.
    var pivotSeat: Int? {
        let open = openSeats
        if open.isEmpty {
            return nil
        }

        let won = hi < bandList.count   // it has beaten at least one song
        let lost = lo > 0               // it has lost to at least one song

        // 1, 2, 4, 8... the jump doubles with every question
        let jump = Int(pow(2.0, Double(max(0, asked - 1))))

        var target = 0
        if won && lost {
            target = (open.count - 1) / 2      // trapped in between: ask about the middle one
        } else if won {
            target = open.count - jump         // keeps winning: jump further up
        } else if lost {
            target = jump - 1                  // keeps losing: jump further down
        } else {
            target = closestSpot(in: open)     // first question: the song scored closest to the slider
        }

        // The open song nearest the target that you didn't skip
        var best: Int? = nil
        var bestDistance = Int.max
        for spot in 0..<open.count {
            let seat = open[spot]
            if skipped.contains(bandList[seat].song.id) {
                continue
            }
            let distance = abs(spot - target)
            if distance < bestDistance {
                bestDistance = distance
                best = seat
            }
        }
        return best
    }

    func closestSpot(in open: [Int]) -> Int {
        var bestSpot = 0
        var bestGap = Double.greatestFiniteMagnitude
        for spot in 0..<open.count {
            let gap = abs(bandList[open[spot]].score - sliderScore)
            if gap < bestGap {
                bestGap = gap
                bestSpot = spot
            }
        }
        return bestSpot
    }

    // Final seat: top of the window, plus other-genre songs in the window you scored higher
    var finalSeat: Int {
        var count = 0
        if lo < hi {
            for i in lo..<hi {
                if bandList[i].score > sliderScore {
                    count += 1
                }
            }
        }
        return lo + count
    }

    // The score it will get: its seat in a box that now has one more song
    var previewScore: Double {
        guard let sentiment = sentiment else {
            return sliderScore
        }
        return scoreFor(sentiment: sentiment, indexInBand: finalSeat, bandSize: bandList.count + 1)
    }

    // MARK: - Actions

    func startComparing() {
        preview.stop()
        let choice = sentimentForScore(sliderScore)
        bandList = store.band(choice).filter { ranked in
            !(ranked.song.source == track.source && ranked.song.externalId == track.externalId)
        }
        lo = 0
        hi = bandList.count
        asked = 0
        skipped = []
        sentiment = choice
    }

    func choose(newSongWins: Bool) {
        guard let pivot = pivotSeat else {
            return
        }
        preview.stop()
        asked += 1
        if newSongWins {
            hi = pivot          // new song goes ABOVE this one
        } else {
            lo = pivot + 1      // new song goes BELOW this one
        }
    }

    func save() async {
        guard let sentiment = sentiment else {
            return
        }
        isSaving = true
        saveError = ""
        do {
            try await store.place(track, sentiment: sentiment, position: finalSeat)
            dismiss()
        } catch {
            saveError = error.localizedDescription
        }
        isSaving = false
    }

    // MARK: - Screens

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Eyebrow(text: "Rank a song")
                    if sentiment == nil {
                        sliderStep
                    } else if let pivot = pivotSeat {
                        headToHeadStep(pivot)
                    } else {
                        doneStep
                    }
                }
                .padding()
            }
            .background(Color.auxPaper)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.auxPaper, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.auxAccent)
                }
            }
            .onDisappear {
                preview.stop()
            }
        }
    }

    // Step 1
    var sliderStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("First, how did it land?")
                .font(displayFont(34))

            HStack(spacing: 16) {
                PlayableArtwork(track: track, size: 100)
                VStack(alignment: .leading, spacing: 4) {
                    Text(track.title)
                        .font(displayFont(22))
                    Text(track.artist)
                        .foregroundColor(.auxMuted)
                }
                Spacer()
            }
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.auxSoft, lineWidth: 1))

            VStack(spacing: 12) {
                HStack {
                    Text(sentimentForScore(sliderScore).label)
                        .font(displayFont(20))
                    Spacer()
                    Text(String(format: "%.1f", sliderScore))
                        .font(displayFont(40))
                        .foregroundColor(.auxInk)
                }
                Slider(value: $sliderScore, in: 0...10, step: 0.1)
                HStack {
                    Text("0.0")
                    Spacer()
                    Text("10.0")
                }
                .font(.caption)
                .foregroundColor(.auxMuted)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.auxSoft, lineWidth: 1))

            Text("Slide to score it. Then a few head-to-head picks against other \(track.genre ?? "") songs you scored about the same find its exact spot.")
                .foregroundColor(.auxMuted)

            PrimaryButton(title: "Continue") {
                startComparing()
            }

            AppleMusicCredit()
        }
    }

    // Step 2
    func headToHeadStep(_ pivot: Int) -> some View {
        let other = bandList[pivot]

        return VStack(alignment: .leading, spacing: 16) {
            Text("Which stays on repeat?")
                .font(displayFont(34))
            Text("Choose the one you'd come back to. We'll find its place among your \"\(sentiment?.label.lowercased() ?? "")\" songs.")
                .foregroundColor(.auxMuted)

            Eyebrow(text: "Choice \(asked + 1)" + (track.genre == nil ? "" : " · " + (track.genre ?? "")))

            ChoiceCard(track: track, caption: "YOUR NEW PICK · " + String(format: "%.1f", sliderScore)) {
                choose(newSongWins: true)
            }

            Text("OR")
                .font(.caption)
                .bold()
                .foregroundColor(.auxAccent)
                .frame(maxWidth: .infinity)

            ChoiceCard(track: other.song.track, caption: "FROM YOUR LIST · " + formatScore(other.score)) {
                choose(newSongWins: false)
            }

            SecondaryButton(title: "Haven't heard the other one · Skip") {
                preview.stop()
                skipped.append(other.song.id)
            }

            SecondaryButton(title: "Change my score") {
                sentiment = nil
            }

            AppleMusicCredit()
        }
    }

    // Step 3
    var doneStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Found its spot")
                .font(displayFont(34))

            HStack(spacing: 16) {
                PlayableArtwork(track: track, size: 90)
                VStack(alignment: .leading) {
                    Text(track.title)
                        .font(.title2)
                        .bold()
                    Text(track.artist)
                        .foregroundColor(.auxMuted)
                }
            }

            HStack {
                Text(sentiment?.label ?? "")
                    .font(.headline)
                Spacer()
                Text(formatScore(previewScore))
                    .font(.system(size: 44, weight: .black))
                    .foregroundColor(scoreColor(previewScore))
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)

            Text("#\(finalSeat + 1) of \(bandList.count + 1) in your \"\(sentiment?.shortName ?? "")\" songs. Scores in that box shift a little to make room.")
                .foregroundColor(.auxMuted)

            if !saveError.isEmpty {
                Text(saveError)
                    .foregroundColor(.auxAccent)
            }

            PrimaryButton(title: "Save to my list", isWorking: isSaving) {
                Task {
                    await save()
                }
            }

            SecondaryButton(title: "Change my score") {
                sentiment = nil
            }
        }
    }
}

// One of the two big song cards: tap the cover to hear it, tap the words to pick it
struct ChoiceCard: View {
    let track: Track
    let caption: String
    let onPick: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            PlayableArtwork(track: track, size: 96)
            Button(action: onPick) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Eyebrow(text: caption)
                        Text(track.title)
                            .font(displayFont(22))
                            .foregroundColor(.auxInk)
                            .multilineTextAlignment(.leading)
                        Text(track.artist)
                            .foregroundColor(.auxMuted)
                    }
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.auxSoft, lineWidth: 1))
    }
}
