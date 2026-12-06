import SwiftUI

@main
struct AUXMilestone2App: App {
    // One store shared by every screen (replaces passing `store` into each view controller)
    @StateObject private var store = SongStore()

    var body: some Scene {
        WindowGroup {
            // NavigationStack replaces Milestone 1's UINavigationController
            NavigationStack {
                HomeView()
            }
            .environmentObject(store)
            .tint(Theme.accent)
            .preferredColorScheme(.light)
        }
    }
}
