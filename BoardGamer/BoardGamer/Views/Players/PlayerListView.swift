import SwiftUI
import SwiftData

struct PlayerListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @State private var showingAddPlayer = false

    var body: some View {
        List {
            ForEach(players) { player in
                HStack(spacing: 12) {
                    Text(String(player.name.prefix(1)))
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(playerColor(for: player.hostingOrder))
                        .clipShape(Circle())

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
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.blue.opacity(0.1))
                        .clipShape(Capsule())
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

    private func playerColor(for index: Int) -> Color {
        let colors: [Color] = [.blue, .green, .orange, .purple, .pink, .red, .teal, .indigo]
        return colors[index % colors.count]
    }
}
