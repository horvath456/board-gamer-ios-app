import SwiftUI
import SwiftData

struct AddPlayerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Player.hostingOrder) private var players: [Player]

    @State private var name = ""
    @State private var address = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Spieler-Info") {
                    TextField("Name", text: $name)
                    TextField("Adresse", text: $address)
                }
            }
            .navigationTitle("Neuer Spieler")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        savePlayer()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func savePlayer() {
        let nextOrder = (players.map(\.hostingOrder).max() ?? -1) + 1
        let player = Player(name: name.trimmingCharacters(in: .whitespaces),
                            address: address.trimmingCharacters(in: .whitespaces),
                            hostingOrder: nextOrder)
        modelContext.insert(player)
        dismiss()
    }
}
