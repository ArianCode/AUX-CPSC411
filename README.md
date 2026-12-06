# AUX: Rank music the way you actually feel about it

**CPSC 411 Mobile Development · Arian Gholamipour**

AUX is an iOS app for ranking songs. You give a song a quick 0–10 gut score, then make a few "which stays on repeat?" picks against songs you've already ranked. AUX turns that into an exact personal ranking, a community Hot 100, and a "you vs. everyone" comparison. Search, charts and 30-second previews come from Apple Music.

| Discover | Hot 100 | Rank queue | Score slider |
|---|---|---|---|
| ![Discover](Final/Screenshots/1-discover.png) | ![Hot 100](Final/Screenshots/2-hot100.png) | ![Rank queue](Final/Screenshots/3-rank-queue.png) | ![Score slider](Final/Screenshots/4-score-slider.png) |

## Run the final app

1. Open **`Final/AUX.xcodeproj`** in Xcode.
2. Pick an iPhone simulator and press **Run** (⌘R).
3. Log in with the demo account: `TeacherDemoAccount@gmail.com` · password `Demo123@!`

Needs an internet connection. The first login can take up to a minute while the server wakes up.

## Milestones

Each folder is its own Xcode project and runs on its own.

| Folder | Milestone | What it is |
|---|---|---|
| [`Milestone1/`](Milestone1) | Milestone 1 · UIKit | Home, My Rankings, Song Detail and an Add/Edit form, with sample songs. [Read more](Milestone1/README.md) |
| [`Milestone2/`](Milestone2) | Milestone 2 · SwiftUI | The same four screens rebuilt in SwiftUI, with a screen-by-screen comparison to Milestone 1. [Read more](Milestone2/README.md) |
| [`Final/`](Final) | Final project · SwiftUI | The full app: accounts, Apple Music search and previews, head-to-head ranking, Library, Hot 100 and Discover. [Read more](Final/README.md) |
