import SwiftUI

// AUX colors (the same palette as Milestones 1 and 2)
extension Color {
    init(hex: UInt) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }

    static let auxPaper = Color(hex: 0xF8F6F1)
    static let auxInk = Color(hex: 0x232822)
    static let auxMuted = Color(hex: 0x73786F)
    static let auxAccent = Color(hex: 0xB94D2D)
    static let auxSoft = Color(hex: 0xECEAE3)
    static let auxGreen = Color(hex: 0x386349)
    static let auxGold = Color(hex: 0xE0B97A)
}

// Green for Loved scores, gold for Fine, rust for Disliked
func scoreColor(_ score: Double) -> Color {
    if score >= 6.67 {
        return .auxGreen
    }
    if score >= 3.34 {
        return Color(hex: 0xA3741C)
    }
    return .auxAccent
}

func formatScore(_ score: Double) -> String {
    return String(format: "%.2f", score)
}

// Album art from Apple Music. Shows a colored square with the first letter while it loads.
struct ArtworkView: View {
    let track: Track
    var size: CGFloat = 52

    var body: some View {
        AsyncImage(url: URL(string: track.artworkUrl ?? "")) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            ZStack {
                Color.auxSoft
                Text(String(track.title.prefix(1)).uppercased())
                    .font(.system(size: size / 2.6, weight: .black))
                    .foregroundColor(.auxMuted)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size / 7))
    }
}

// Artwork + title + artist
struct TrackRow: View {
    let track: Track
    var subtitle: String = ""

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(track: track)
            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(.custom("Avenir-Heavy", size: 17))
                    .foregroundColor(.auxInk)
                    .lineLimit(1)
                Text(subtitle.isEmpty ? track.artist : subtitle)
                    .font(.subheadline)
                    .foregroundColor(.auxMuted)
                    .lineLimit(1)
            }
        }
    }
}

// "YOU 9.57" / "AUX 9.79"
struct ScoreColumn: View {
    let label: String
    let score: Double

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(label)
                .font(.system(size: 10, weight: .heavy))
                .tracking(1.5)
                .foregroundColor(.auxMuted)
            Text(formatScore(score))
                .font(.custom("Avenir-Heavy", size: 20))
                .foregroundColor(scoreColor(score))
        }
    }
}

// Rounded filter button
struct ChipButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .bold()
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.auxInk : Color.auxSoft)
                .foregroundColor(isSelected ? .white : .auxInk)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// Big rust-colored button
struct PrimaryButton: View {
    let title: String
    var isWorking: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if isWorking {
                    ProgressView()
                        .tint(.white)
                }
                Text(title)
                    .bold()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.auxAccent)
            .foregroundColor(.white)
            .cornerRadius(14)
        }
        .disabled(isWorking)
    }
}

// Light gray button
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .bold()
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.auxSoft)
                .foregroundColor(.auxInk)
                .cornerRadius(14)
        }
    }
}

// Album art with a play button in the corner and a progress line along the bottom
struct PlayableArtwork: View {
    @EnvironmentObject var preview: PreviewPlayer
    let track: Track
    var size: CGFloat = 90

    func iconName(_ status: PreviewStatus) -> String {
        if status == .playing {
            return "pause.fill"
        }
        if status == .unavailable {
            return "speaker.slash.fill"
        }
        return "play.fill"
    }

    var body: some View {
        let status = preview.statusOf(track)
        let buttonSize = max(30, size * 0.3)

        ArtworkView(track: track, size: size)
            .overlay(alignment: .bottomLeading) {
                if status == .playing || status == .paused {
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: size * preview.progress, height: 4)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: size / 7))
            .overlay(alignment: .bottomTrailing) {
                Button {
                    preview.toggle(track)
                } label: {
                    ZStack {
                        Circle()
                            .fill(status == .unavailable ? Color.gray : Color.auxInk)
                        if status == .loading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: iconName(status))
                                .font(.system(size: buttonSize * 0.4, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .frame(width: buttonSize, height: buttonSize)
                }
                .buttonStyle(.borderless)
                .disabled(status == .unavailable)
                .padding(6)
            }
    }
}

// MARK: - Fonts and screen styling (matches the App Store screenshots)

// The heavy display font AUX uses for headings
func displayFont(_ size: CGFloat) -> Font {
    return .custom("Avenir-Black", size: size)
}

// Small orange label in capitals, like "LOVED IT" or "52 TO RANK"
struct Eyebrow: View {
    let text: String
    var color: Color = .auxAccent

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .heavy))
            .tracking(2)
            .foregroundColor(color)
    }
}

// Section heading: "Your hottest takes"            "vs. AUX"
struct SectionHeading: View {
    let title: String
    var note: String = ""

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(displayFont(22))
                .foregroundColor(.auxInk)
            Spacer()
            Text(note)
                .font(.subheadline)
                .foregroundColor(.auxMuted)
        }
        .textCase(nil)
        .padding(.top, 8)
    }
}

// Band heading in the Library: "LOVED IT"            "47 songs"
struct BandHeading: View {
    let title: String
    let note: String

    var body: some View {
        HStack {
            Eyebrow(text: title)
            Spacer()
            Text(note)
                .font(.caption)
                .foregroundColor(.auxMuted)
        }
        .textCase(nil)
    }
}

extension View {
    // Centered header with an orange eyebrow over the title, and the profile button
    func auxHeader(_ eyebrow: String, _ title: String) -> some View {
        return self
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Eyebrow(text: eyebrow)
                        Text(title)
                            .font(displayFont(20))
                            .foregroundColor(.auxInk)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    ProfileMenu()
                }
            }
            .toolbarBackground(Color.auxPaper, for: .navigationBar)
    }

    // Flat list on the paper background (no gray cards)
    func auxList() -> some View {
        return self
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.auxPaper)
    }

    // One flat row: paper background, no divider line
    func auxRow() -> some View {
        return self
            .listRowBackground(Color.auxPaper)
            .listRowSeparator(.hidden)
    }

    // Makes a row open the song page when tapped, without the gray › arrow
    func opensSongPage(_ track: Track) -> some View {
        return self.background(
            NavigationLink(destination: SongDetailView(track: track)) {
                EmptyView()
            }
            .opacity(0)
        )
    }
}

// Apple asks apps that play its previews to say so
struct AppleMusicCredit: View {
    var body: some View {
        Text("Music data and previews courtesy of Apple Music")
            .font(.caption)
            .foregroundColor(.auxMuted)
            .frame(maxWidth: .infinity)
    }
}
