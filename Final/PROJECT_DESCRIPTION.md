# AUX: Personal Music Rankings (Final)

## Purpose

Star ratings stop meaning anything after a few hundred songs: a dozen tracks end up as "5 stars" and nothing tells you which one you'd actually replay. AUX replaces star ratings with quick head-to-head picks. Comparing two songs is easy, and AUX does the math to place each song on an exact 0–10 list. Your list then feeds a community Hot 100 and shows where your taste differs from everyone else's.

**Target users:** music listeners who want to keep track of what they think of songs and compare their taste with friends.

## Screens

1. **Log in / Sign up:** create an account or log in; the session is remembered.
2. **Hot 100:** everyone's rankings combined into one chart, with genre filters, your score, and the AUX average.
3. **Discover:** Apple Music search; "your hottest takes" (songs where your score is furthest from AUX's); trending Apple Music songs by genre.
4. **Add (floating + button):** search Apple Music, or paste a playlist link, to fill your rank queue.
5. **Rank:** your queue, with an "Up next" card and a 30-second preview.
6. **Rank a song (sheet):** score slider → head-to-head picks → final score → save.
7. **Library:** your ranked list by band (Loved / Fine / Disliked), with search, filters and swipe to remove.
8. **Song page:** big artwork with preview, your score vs. AUX's, and rank or queue buttons.

## Navigation

```
Log in / Sign up
       |
   Tab bar ── Discover ── Hot 100 ── Rank ── Library      (+) floating button → Add
                 |          |          |        |
                 └──────────┴── Song page ──────┘
                                   |
                         Rank a song (sheet):
                  slider → head-to-head → save
```

## How ranking works

1. The slider picks a band: Loved (6.67–10), Fine (3.34–6.66) or Didn't like it (0–3.33).
2. Head-to-head picks against songs of the same genre in that band find the exact spot. Picks start near your slider score, jump 1, 2, 4… songs while the new song keeps winning or losing, then split the difference (binary search). Even long lists take only a few picks.
3. Scores are spread evenly down each band: `score = max − (max − min) × seat ÷ bandSize`. Adding a song re-spaces its band.
4. The Hot 100 sorts by a Bayesian average, so one person's 10.00 can't outrank a song many people love.
