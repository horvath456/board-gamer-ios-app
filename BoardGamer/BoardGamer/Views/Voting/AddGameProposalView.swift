import SwiftUI
import SwiftData

struct AddGameProposalView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""

    let gameNight: GameNight

    @State private var name = ""
    @State private var minPlayers = ""
    @State private var maxPlayers = ""

    var currentPlayer: Player? {
        players.first { $0.id.uuidString == currentPlayerID }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Spiel") {
                    TextField("Spielname", text: $name)
                }

                Section("Spieleranzahl (optional)") {
                    TextField("Min. Spieler", text: $minPlayers)
                        .keyboardType(.numberPad)
                    TextField("Max. Spieler", text: $maxPlayers)
                        .keyboardType(.numberPad)
                }

                if currentPlayer == nil {
                    Section {
                        Label("Bitte zuerst in den Einstellungen einen Spieler auswählen.",
                              systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Spiel vorschlagen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Vorschlagen") {
                        addProposal()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || currentPlayer == nil)
                }
            }
        }
    }

    private func addProposal() {
        let proposal = GameProposal(
            name: name.trimmingCharacters(in: .whitespaces),
            minPlayers: Int(minPlayers),
            maxPlayers: Int(maxPlayers),
            proposedBy: currentPlayer,
            gameNight: gameNight
        )
        modelContext.insert(proposal)
        dismiss()
    }
}
