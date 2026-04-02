import SwiftUI
import SwiftData

struct CreateGameNightView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @Query(sort: \GameNight.date) private var gameNights: [GameNight]

    @State private var date = Date()
    @State private var selectedHost: Player?
    @State private var status: GameNightStatus = .planning

    var suggestedHost: Player? {
        HostRotation.nextHost(players: players, gameNights: gameNights)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Termin") {
                    DatePicker("Datum & Uhrzeit", selection: $date)
                }

                Section("Gastgeber:in") {
                    if players.isEmpty {
                        Text("Erst Spieler anlegen")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Gastgeber:in", selection: $selectedHost) {
                            Text("Nicht ausgewählt").tag(nil as Player?)
                            ForEach(players) { player in
                                Text("\(player.name) – \(player.address)").tag(player as Player?)
                            }
                        }

                        if let suggested = suggestedHost {
                            Button("Vorschlag übernehmen: \(suggested.name)") {
                                selectedHost = suggested
                            }
                            .font(.footnote)
                        }
                    }
                }

                Section("Status") {
                    Picker("Status", selection: $status) {
                        ForEach(GameNightStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                }
            }
            .navigationTitle("Neuer Spieleabend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Erstellen") {
                        createGameNight()
                    }
                    .disabled(selectedHost == nil)
                }
            }
            .onAppear {
                selectedHost = suggestedHost
            }
        }
    }

    private func createGameNight() {
        let night = GameNight(date: date, host: selectedHost, status: status)
        modelContext.insert(night)

        if let host = selectedHost {
            NotificationManager.scheduleFoodReminder(for: night, hostName: host.name)
            NotificationManager.scheduleGameNightReminder(for: night, hostName: host.name)
        }

        dismiss()
    }
}
