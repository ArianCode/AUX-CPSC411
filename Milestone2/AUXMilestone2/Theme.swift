import SwiftUI

// Same colors as Milestone 1's Theme.swift
enum Theme {
    static let background = Color(red: 0.973, green: 0.965, blue: 0.945)
    static let accent = Color(red: 0.725, green: 0.302, blue: 0.176)
    static let ink = Color(red: 0.137, green: 0.157, blue: 0.133)
}

// The music-note artwork box at the top of Home and Song Detail
struct ArtworkView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Theme.accent.opacity(0.10))
            Image(systemName: "music.note")
                .resizable()
                .scaledToFit()
                .padding(36)
                .foregroundColor(Theme.accent)
        }
        .frame(height: 140)
        .accessibilityHidden(true)
    }
}

// The filled rust-colored button look (used by Buttons and NavigationLinks)
struct FilledButtonLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.accent)
            .foregroundColor(.white)
            .cornerRadius(12)
    }
}

extension View {
    // Paper background and a matching navigation bar on every screen
    func auxScreen() -> some View {
        return self
            .background(Theme.background)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}
