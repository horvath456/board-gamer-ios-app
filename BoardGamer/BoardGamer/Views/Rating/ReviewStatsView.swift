import SwiftUI
import SwiftData

struct ReviewStatsView: View {
    @Query(sort: \GameNight.date) private var gameNights: [GameNight]
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @Query private var allGameRatings: [GameRating]

    var completedNights: [GameNight] {
        gameNights.filter { $0.status == .completed }
    }

    var allRatings: [Rating] {
        completedNights.flatMap { $0.ratings }
    }

    var body: some View {
        List {
            if allRatings.isEmpty {
                ContentUnavailableView(
                    "Keine Bewertungen",
                    systemImage: "star.slash",
                    description: Text("Bewertungen erscheinen hier nach abgeschlossenen Spieleabenden.")
                )
            } else {
                overallSection
                gameRankingSection
                hostRankingSection
                recentReviewsSection
            }
        }
        .navigationTitle("Statistiken")
    }

    var overallSection: some View {
        Section("Gesamtübersicht") {
            let avgHost = average(allRatings.map(\.hostRating))
            let avgFood = average(allRatings.map(\.foodRating))
            let avgOverall = average(allRatings.map(\.overallRating))

            StatsRow(label: "Gastgeber:in", average: avgHost, icon: "person.fill", color: .blue)
            StatsRow(label: "Essen", average: avgFood, icon: "fork.knife", color: .orange)
            StatsRow(label: "Gesamteindruck", average: avgOverall, icon: "star.fill", color: .yellow)

            LabeledContent("Bewertungen gesamt", value: "\(allRatings.count)")
            LabeledContent("Abgeschlossene Abende", value: "\(completedNights.count)")
        }
    }

    var gameRankingSection: some View {
        Section("Spiele-Ranking") {
            let rankings = gameRankings()
            if rankings.isEmpty {
                Text("Noch keine Spielbewertungen")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(rankings.enumerated()), id: \.element.name) { index, entry in
                    HStack(spacing: 12) {
                        Text("\(index + 1).")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .frame(width: 28)

                        VStack(alignment: .leading) {
                            Text(entry.name)
                                .font(.headline)
                            Text("\(entry.ratingCount)x bewertet")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                                .font(.caption)
                            Text(String(format: "%.1f", entry.avgRating))
                                .font(.headline)
                        }
                    }
                }
            }
        }
    }

    var hostRankingSection: some View {
        Section("Gastgeber:in-Ranking") {
            let rankings = hostRankings()
            if rankings.isEmpty {
                Text("Noch nicht genug Daten")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(rankings.enumerated()), id: \.element.player.id) { index, entry in
                    HStack(spacing: 12) {
                        Text("\(index + 1).")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .frame(width: 28)

                        VStack(alignment: .leading) {
                            Text(entry.player.name)
                                .font(.headline)
                            Text("\(entry.nightCount)x Gastgeber:in")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            HStack(spacing: 2) {
                                Image(systemName: "star.fill")
                                    .foregroundStyle(.yellow)
                                    .font(.caption)
                                Text(String(format: "%.1f", entry.avgRating))
                                    .font(.headline)
                            }
                        }
                    }
                }
            }
        }
    }

    var recentReviewsSection: some View {
        Section("Letzte Bewertungen") {
            let recent = allRatings.sorted { $0.timestamp > $1.timestamp }.prefix(5)
            ForEach(Array(recent)) { rating in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(rating.player?.name ?? "Unbekannt")
                            .font(.subheadline)
                            .bold()
                        Spacer()
                        Text(rating.timestamp, format: .dateTime.day().month())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    HStack(spacing: 12) {
                        MiniStat(icon: "person.fill", value: rating.hostRating)
                        MiniStat(icon: "fork.knife", value: rating.foodRating)
                        MiniStat(icon: "star.fill", value: rating.overallRating)
                    }
                    if let comment = rating.comment, !comment.isEmpty {
                        Text("\"\(comment)\"")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .italic()
                    }
                }
            }
        }
    }

    private func gameRankings() -> [(name: String, avgRating: Double, ratingCount: Int)] {
        var grouped: [String: [Int]] = [:]
        for gr in allGameRatings {
            grouped[gr.gameName, default: []].append(gr.rating)
        }
        return grouped.map { (name: $0.key, avgRating: average($0.value), ratingCount: $0.value.count) }
            .sorted { $0.avgRating > $1.avgRating }
    }

    private func average(_ values: [Int]) -> Double {
        guard !values.isEmpty else { return 0 }
        return Double(values.reduce(0, +)) / Double(values.count)
    }

    private func hostRankings() -> [(player: Player, avgRating: Double, nightCount: Int)] {
        var result: [(player: Player, avgRating: Double, nightCount: Int)] = []
        for player in players {
            let hostedNights = completedNights.filter { $0.host?.id == player.id }
            guard !hostedNights.isEmpty else { continue }
            let ratings = hostedNights.flatMap { $0.ratings }
            guard !ratings.isEmpty else { continue }
            let avg = average(ratings.map(\.hostRating))
            result.append((player: player, avgRating: avg, nightCount: hostedNights.count))
        }
        return result.sorted { $0.avgRating > $1.avgRating }
    }
}

struct StatsRow: View {
    let label: String
    let average: Double
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            Label(label, systemImage: icon)
                .foregroundStyle(color)
            Spacer()
            HStack(spacing: 4) {
                Text(String(format: "%.1f", average))
                    .font(.headline)
                Text("/ 5")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: average, total: 5)
                .frame(width: 60)
                .tint(color)
        }
    }
}

struct MiniStat: View {
    let icon: String
    let value: Int

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.caption)
                .bold()
        }
    }
}
