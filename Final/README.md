# AUX: CPSC 411 Final Project (SwiftUI + Apple Music)

AUX is an iOS app for ranking music the way you actually feel about it. You give a song a quick 0–10 gut score, then make a few "which stays on repeat?" picks against songs you already ranked. AUX turns that into a precise personal ranking, a community Hot 100, and a "you vs. everyone" comparison.

Built in **SwiftUI** (Swift 5, iOS 17+). Milestone 1 built the screens in UIKit and Milestone 2 rebuilt them in SwiftUI with sample data. This final version connects SwiftUI to real data: accounts, saved rankings, and Apple Music search, charts and 30-second previews.

## Run

1. Open `AUX.xcodeproj` in Xcode (built with Xcode 26).
2. Pick an iPhone simulator and press **Run** (⌘R).
3. Log in with the demo account: `TeacherDemoAccount@gmail.com` (or username `demoaccount`) · password `Demo123@!`. You can also create your own account on the **Sign up** tab.

No API keys, CocoaPods or packages are needed. The app needs an internet connection. The AUX server runs on a free Render plan, so the first request after a quiet period can take up to a minute while it wakes up.

## Screenshots

| Discover | Hot 100 | Rank queue | Score slider |
|---|---|---|---|
| ![Discover](Screenshots/1-discover.png) | ![Hot 100](Screenshots/2-hot100.png) | ![Rank queue](Screenshots/3-rank-queue.png) | ![Score slider](Screenshots/4-score-slider.png) |

## How it grew from Milestones 1 and 2

[Milestone 1](../Milestone1) (UIKit) and [Milestone 2](../Milestone2) (SwiftUI) built the core screens with sample data: Home, My Rankings, Song Detail, and an Add/Edit form. The final app keeps the same idea (a personal list of ranked songs with a detail page) and grows it into the full product:

- Sample data → real accounts and Apple Music data through the AUX server
- One rating slider per song → slider plus head-to-head picks, with scores spread evenly per band
- One list → five areas: Discover, Hot 100, Rank queue, Library and song pages
- New: 30-second previews, playlist import, and a community chart built from everyone's rankings

## How the app reaches Apple Music

```
iPhone app (SwiftUI)  --HTTPS + login token-->  AUX server (NestJS, Render)  --signed MusicKit token-->  Apple Music API
```

The app never holds the Apple Music key. The AUX server signs a short-lived MusicKit developer token with the team's private key and calls `api.music.apple.com` on the app's behalf. The app uses these server endpoints (`AUX/API/Endpoints.swift`):

| Endpoint | Used for |
|---|---|
| `POST /auth/signup`, `POST /auth/login`, `GET /me` | Accounts and staying logged in |
| `GET /songs/search?q=` | Apple Music catalog search (Discover, Add) |
| `GET /charts?genre=` | Apple Music's most-played songs (Discover › Trending) |
| `GET /songs/preview` | Link to a song's 30-second Apple Music preview |
| `POST /songs/resolve` | Saves an Apple Music song in AUX before ranking it |
| `POST /playlists/import` | Reads an Apple Music or Spotify playlist link (Add) |
| `GET /me/rankings`, `PUT /me/rankings/:id`, `DELETE /me/rankings/:id` | Your ranked list |
| `GET /charts/community` | The Hot 100 |
| `GET /charts/community/songs?ids=` | Everyone's average score per song |

## Code map

| Folder / file | What it does |
|---|---|
| `AUXApp.swift` | App entry; shows loading, login, or the tabs |
| `API/APIClient.swift` | One `URLSession` request function with JSON and error handling |
| `API/Endpoints.swift` | One function per server endpoint |
| `API/Models.swift` | `Codable` structs for the server's JSON |
| `Logic/Scoring.swift` | Rating math: three score bands and even spacing |
| `Logic/Session.swift` | Login state; token saved in `UserDefaults` |
| `Logic/MusicStore.swift` | Rankings (server) and rank queue (saved on the phone) |
| `Logic/PreviewPlayer.swift` | `AVPlayer` previews, one at a time |
| `Views/` | One file per screen, plus `Theme.swift` for shared pieces |

## Course concepts used

SwiftUI views and composition, `@State`, `@StateObject` / `@EnvironmentObject` with `ObservableObject`, `TabView`, `NavigationStack` + `NavigationLink`, `.sheet`, `List` / `Section` / `ForEach`, `.searchable`, `.refreshable`, `.swipeActions`, `Slider`, `Picker`, `AsyncImage`, `async`/`await` networking with `URLSession`, `Codable` JSON, `UserDefaults`, and `AVPlayer`.
