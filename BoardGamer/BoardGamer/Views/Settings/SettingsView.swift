import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""

    var currentPlayer: Player? {
        players.first { $0.id.uuidString == currentPlayerID }
    }

    var body: some View {
        Form {
            Section("Aktueller Spieler") {
                if players.isEmpty {
                    Text("Noch keine Spieler angelegt")
                        .foregroundStyle(.secondary)
                } else {
                    Picker("Ich bin", selection: $currentPlayerID) {
                        Text("Nicht ausgewählt").tag("")
                        ForEach(players) { player in
                            Text(player.name).tag(player.id.uuidString)
                        }
                    }
                }
            }

            if let player = currentPlayer {
                Section("Profil") {
                    LabeledContent("Name", value: player.name)
                    LabeledContent("Adresse", value: player.address)
                    LabeledContent("Gastgeber-Position", value: "#\(player.hostingOrder + 1)")
                }
            }

            Section("Benachrichtigungen") {
                Button("Test-Notification (5 Sek.)") {
                    NotificationManager.scheduleTestNotification()
                }
            }

            Section("Demo") {
                Button("Beispieldaten laden") {
                    SampleData.populate(context: modelContext)
                }

                Button("Alle Daten löschen", role: .destructive) {
                    deleteAllData()
                }
            }

            Section("Info") {
                LabeledContent("Version", value: "1.0")
                LabeledContent("App", value: "Board Gamer")
            }
        }
        .navigationTitle("Einstellungen")
    }

    private func deleteAllData() {
        try? modelContext.delete(model: GameRating.self)
        try? modelContext.delete(model: Vote.self)
        try? modelContext.delete(model: Rating.self)
        try? modelContext.delete(model: Message.self)
        try? modelContext.delete(model: FoodPreference.self)
        try? modelContext.delete(model: GameProposal.self)
        try? modelContext.delete(model: GameNight.self)
        try? modelContext.delete(model: Player.self)
        currentPlayerID = ""
    }
}
