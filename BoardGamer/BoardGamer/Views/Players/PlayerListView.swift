import SwiftUI
import SwiftData

struct PlayerListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @State private var showingAddPlayer = false

    var body: some View {
        List {
            ForEach(players) { player in
                HStack {
                    VStack(alignment: .leading) {
                        Text(player.name)
                            .font(.headline)
                        Text(player.address)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("#\(player.hostingOrder + 1)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .onDelete(perform: deletePlayers)
            .onMove(perform: movePlayers)
        }
        .navigationTitle("Spieler")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddPlayer = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddPlayer) {
            AddPlayerView()
        }
        .overlay {
            if players.isEmpty {
                ContentUnavailableView(
                    "Keine Spieler",
                    systemImage: "person.3",
                    description: Text("Füge Spieler hinzu, um loszulegen.")
                )
            }
        }
    }

    private func deletePlayers(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(players[index])
        }
    }

    private func movePlayers(from source: IndexSet, to destination: Int) {
        var reordered = players
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, player) in reordered.enumerated() {
            player.hostingOrder = index
        }
    }
}
