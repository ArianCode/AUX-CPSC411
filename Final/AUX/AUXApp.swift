import SwiftUI
import AVFoundation

@main
struct AUXApp: App {
    @StateObject private var session = Session()
    @StateObject private var store = MusicStore()
    @StateObject private var preview = PreviewPlayer()

    init() {
        // Lets previews play even when the iPhone's silent switch is on
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .environmentObject(store)
                .environmentObject(preview)
                .tint(.auxAccent)
        }
    }
}

// Shows a loading screen, the login screen, or the app
struct RootView: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var store: MusicStore

    var body: some View {
        Group {
            if session.isStarting {
                VStack(spacing: 16) {
                    Text("AUX")
                        .font(.system(size: 56, weight: .black))
                        .foregroundColor(.auxAccent)
                    ProgressView()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.auxPaper)
            } else if session.user == nil {
                AuthView()
            } else {
                MainTabView()
            }
        }
        .task {
            await session.restore()
        }
    }
}
