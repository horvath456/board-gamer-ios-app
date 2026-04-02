import SwiftUI
import SwiftData

struct FoodPreferenceView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""

    let gameNight: GameNight

    @State private var selectedCuisine: CuisineType = .pizza

    var currentPlayer: Player? {
        players.first { $0.id.uuidString == currentPlayerID }
    }

    var existingPreference: FoodPreference? {
        guard let player = currentPlayer else { return nil }
        return gameNight.foodPreferences.first { $0.player?.id == player.id }
    }

    var body: some View {
        NavigationStack {
            Form {
                if currentPlayer == nil {
                    Section {
                        Label("Bitte zuerst in den Einstellungen einen Spieler auswählen.",
                              systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                    }
                } else {
                    if let existing = existingPreference {
                        Section {
                            Label("Deine Wahl: \(existing.cuisine.rawValue)", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                    }

                    Section("Essensrichtung wählen") {
                        ForEach(CuisineType.allCases, id: \.self) { cuisine in
                            Button {
                                selectedCuisine = cuisine
                            } label: {
                                HStack {
                                    Text(cuisineEmoji(cuisine))
                                    Text(cuisine.rawValue)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    if selectedCuisine == cuisine {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.blue)
                                    }
                                }
                            }
                        }
                    }

                    Section("Aktuelle Stimmen") {
                        if gameNight.foodPreferences.isEmpty {
                            Text("Noch keine Stimmen")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(cuisineCounts, id: \.cuisine) { item in
                                HStack {
                                    Text("\(cuisineEmoji(item.cuisine)) \(item.cuisine.rawValue)")
                                    Spacer()
                                    Text("\(item.count) Stimme\(item.count == 1 ? "" : "n")")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Essenswahl")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        savePreference()
                    }
                    .disabled(currentPlayer == nil)
                }
            }
            .onAppear {
                if let existing = existingPreference {
                    selectedCuisine = existing.cuisine
                }
            }
        }
    }

    var cuisineCounts: [(cuisine: CuisineType, count: Int)] {
        var counts: [CuisineType: Int] = [:]
        for pref in gameNight.foodPreferences {
            counts[pref.cuisine, default: 0] += 1
        }
        return counts.map { ($0.key, $0.value) }.sorted { $0.count > $1.count }
    }

    private func savePreference() {
        guard let player = currentPlayer else { return }

        if let existing = existingPreference {
            existing.cuisine = selectedCuisine
            existing.timestamp = Date()
        } else {
            let pref = FoodPreference(player: player, gameNight: gameNight, cuisine: selectedCuisine)
            modelContext.insert(pref)
        }
        dismiss()
    }

    private func cuisineEmoji(_ cuisine: CuisineType) -> String {
        switch cuisine {
        case .italian: "🍕"
        case .greek: "🥙"
        case .turkish: "🥘"
        case .asian: "🍜"
        case .indian: "🍛"
        case .burger: "🍔"
        case .pizza: "🍕"
        case .other: "🍽️"
        }
    }
}
