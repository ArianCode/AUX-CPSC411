import SwiftUI

// Four tabs (Discover, Hot 100, Rank, Library) plus a floating + button that opens Add
struct MainTabView: View {
    @EnvironmentObject var store: MusicStore
    @State private var showAdd = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView {
                DiscoverView()
                    .tabItem {
                        Label("Discover", systemImage: "safari")
                    }

                Hot100View()
                    .tabItem {
                        Label("Hot 100", systemImage: "flame")
                    }

                RankView()
                    .tabItem {
                        Label("Rank", systemImage: "arrow.up.arrow.down")
                    }
                    .badge(store.queue.count)

                LibraryView()
                    .tabItem {
                        Label("Library", systemImage: "books.vertical")
                    }
            }

            // Floating + button
            Button {
                showAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 58, height: 58)
                    .background(Circle().fill(Color.auxAccent))
                    .shadow(color: Color.auxAccent.opacity(0.4), radius: 8, y: 4)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 96)
        }
        .sheet(isPresented: $showAdd) {
            AddView()
        }
        .task {
            await store.refresh()
        }
    }
}

// Profile button for the top bar: your initial in a circle; tap for your username and Log out
struct ProfileMenu: View {
    @EnvironmentObject var session: Session
    @EnvironmentObject var store: MusicStore

    var body: some View {
        Menu {
            Text("@" + (session.user?.username ?? ""))
            Text("\(store.rankings.count) songs ranked")
            Button("Log out", role: .destructive) {
                store.clear()
                session.logOut()
            }
        } label: {
            Text(String((session.user?.username ?? "?").prefix(1)).uppercased())
                .font(.system(size: 15, weight: .heavy))
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color.auxInk))
        }
    }
}
