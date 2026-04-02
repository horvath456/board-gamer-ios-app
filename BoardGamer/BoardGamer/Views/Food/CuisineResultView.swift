import SwiftUI

struct CuisineResultView: View {
    let gameNight: GameNight

    var cuisineCounts: [(cuisine: CuisineType, count: Int)] {
        var counts: [CuisineType: Int] = [:]
        for pref in gameNight.foodPreferences {
            counts[pref.cuisine, default: 0] += 1
        }
        return counts.map { ($0.key, $0.value) }.sorted { $0.count > $1.count }
    }

    var totalVotes: Int {
        gameNight.foodPreferences.count
    }

    var body: some View {
        NavigationStack {
            List {
                if cuisineCounts.isEmpty {
                    ContentUnavailableView(
                        "Keine Stimmen",
                        systemImage: "fork.knife",
                        description: Text("Noch niemand hat abgestimmt.")
                    )
                } else {
                    Section("Ergebnis") {
                        ForEach(cuisineCounts, id: \.cuisine) { item in
                            HStack {
                                Text(item.cuisine.rawValue)
                                    .font(.headline)
                                Spacer()
                                Text("\(item.count) von \(totalVotes)")
                                    .foregroundStyle(.secondary)
                                ProgressView(value: Double(item.count), total: Double(totalVotes))
                                    .frame(width: 60)
                            }
                        }
                    }

                    if let winner = cuisineCounts.first {
                        Section("Empfehlung") {
                            Label {
                                VStack(alignment: .leading) {
                                    Text("Bestelle \(winner.cuisine.rawValue)!")
                                        .font(.headline)
                                    Text("\(winner.count) von \(totalVotes) Stimmen")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                Image(systemName: "trophy.fill")
                                    .foregroundStyle(.yellow)
                            }
                        }
                    }

                    Section("Einzelstimmen") {
                        ForEach(gameNight.foodPreferences.sorted { ($0.player?.name ?? "") < ($1.player?.name ?? "") }) { pref in
                            LabeledContent(pref.player?.name ?? "Unbekannt", value: pref.cuisine.rawValue)
                        }
                    }
                }
            }
            .navigationTitle("Essensabstimmung")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
