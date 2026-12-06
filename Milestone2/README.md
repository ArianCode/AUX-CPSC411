# AUX: CPSC 411 Milestone 2 (SwiftUI)

The Milestone 1 screens rebuilt in SwiftUI. Same app, same purpose (a personal, ranked collection of songs), same four screens, same sample songs and colors. Only the UI framework changed: UIKit view controllers became SwiftUI views.

## Run

1. Open `AUXMilestone2.xcodeproj` in Xcode (built with Xcode 26).
2. Pick an iPhone simulator and press **Run** (⌘R).

No network, accounts, API keys or packages are needed. Like Milestone 1, the songs live in memory, so relaunching resets them.

## Milestone 1 → Milestone 2, screen by screen

| Milestone 1 (UIKit) | Milestone 2 (SwiftUI) | How it's built in SwiftUI |
|---|---|---|
| `HomeViewController` | `HomeView` | `ScrollView` + `VStack`, two `NavigationLink` buttons, song count updates on its own |
| `SongListViewController` (`UITableView`) | `SongListView` | `List` + `ForEach`, `NavigationLink` rows, `+` in `.toolbar` |
| `SongDetailViewController` | `SongDetailView` | `ScrollView` + `VStack`, reads the song from the shared store so edits show immediately |
| `SongFormViewController` (Add and Edit) | `SongFormView` (Add and Edit) | `TextField`, `Slider` and `TextEditor` bound to `@State`, `.alert` for missing fields, `dismiss()` to go back |
| `UINavigationController` | `NavigationStack` | Push navigation and back buttons |
| `SongStore` passed into each controller | `SongStore` as `ObservableObject` | `@Published` songs, shared with `@StateObject` + `@EnvironmentObject` |
| `Theme.swift` (UIColor, UILabel, UIButton helpers) | `Theme.swift` (Color, small reusable views) | `ArtworkView`, `FilledButtonLabel` |

## Files

| File | What it does |
|---|---|
| `AUXMilestone2App.swift` | App entry; creates the shared `SongStore` and the `NavigationStack` |
| `Song.swift` | `Song` model and `SongStore` with the six sample songs |
| `Theme.swift` | Colors and shared views |
| `HomeView.swift` | Home |
| `SongListView.swift` | My Rankings |
| `SongDetailView.swift` | Song Detail |
| `SongFormView.swift` | Add Song / Edit Song |

## Next

The [final project](../Final) keeps this SwiftUI approach and connects it to real data: accounts, Apple Music search and previews, head-to-head ranking and a community Hot 100.
