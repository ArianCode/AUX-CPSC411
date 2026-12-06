import Foundation

// AUX's rating math. The AUX server uses the same rules;
// the app uses them to preview a score before saving.

// Best box first
let sentimentOrder: [Sentiment] = [.loved, .fine, .disliked]

// Which box does a slider score fall in?
func sentimentForScore(_ score: Double) -> Sentiment {
    if score >= Sentiment.loved.minScore {
        return .loved
    }
    if score >= Sentiment.fine.minScore {
        return .fine
    }
    return .disliked
}

// The score for the song in seat `indexInBand` of a box with `bandSize` songs.
// Seat 0 is the best. Songs are spaced evenly from the top of the box down.
// Example: Loved box with 47 songs -> seat 1 gets 10 - (3.33 * 1 / 47) = 9.93
func scoreFor(sentiment: Sentiment, indexInBand: Int, bandSize: Int) -> Double {
    let top = sentiment.maxScore
    let bottom = sentiment.minScore
    let stepsDown = (top - bottom) * Double(indexInBand) / Double(bandSize)
    let raw = top - stepsDown
    return (raw * 100).rounded() / 100   // round to 2 decimals
}

// Genres that count as the same in head-to-head picks ("Rap" with "Hip-Hop/Rap").
// Same genre groups the AUX server uses for its charts.
func genreGroup(_ genre: String?) -> String {
    let g = (genre ?? "").lowercased()
    if g.contains("k-pop") { return "k-pop" }
    if g.contains("hip-hop") || g.contains("rap") { return "hip-hop" }
    if g.contains("r&b") || g.contains("soul") { return "rnb" }
    if g.contains("alternative") || g.contains("indie") { return "alternative" }
    if g.contains("country") { return "country" }
    if g.contains("latin") || g.contains("reggaeton") { return "latin" }
    if g.contains("dance") || g.contains("electronic") || g.contains("house") { return "dance" }
    if g.contains("rock") || g.contains("metal") { return "rock" }
    if g.contains("pop") { return "pop" }
    return g
}
