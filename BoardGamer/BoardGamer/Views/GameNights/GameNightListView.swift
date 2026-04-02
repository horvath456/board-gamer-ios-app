import SwiftUI
import SwiftData

struct GameNightListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GameNight.date, order: .reverse) private var gameNights: [GameNight]
    @State private var showingCreate = false

    var upcomingNights: [GameNight] {
        gameNights.filter { $0.status != .completed }
    }

    var pastNights: [GameNight] {
        gameNights.filter { $0.status == .completed }
    }

    var body: some View {
        List {
            if !upcomingNights.isEmpty {
                Section("Anstehend") {
                    ForEach(upcomingNights) { night in
                        NavigationLink(value: night) {
                            GameNightRow(gameNight: night)
                        }
                    }
                    .onDelete { offsets in
                        deleteNights(offsets, from: upcomingNights)
                    }
                }
            }

            if !pastNights.isEmpty {
                Section("Vergangen") {
                    ForEach(pastNights) { night in
                        NavigationLink(value: night) {
                            GameNightRow(gameNight: night)
                        }
                    }
                    .onDelete { offsets in
                        deleteNights(offsets, from: pastNights)
                    }
                }
            }
        }
        .navigationTitle("Spieleabende")
        .navigationDestination(for: GameNight.self) { night in
            GameNightDetailView(gameNight: night)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingCreate = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingCreate) {
            CreateGameNightView()
        }
        .overlay {
            if gameNights.isEmpty {
                ContentUnavailableView(
                    "Keine Spieleabende",
                    systemImage: "calendar",
                    description: Text("Erstelle einen neuen Spieleabend.")
                )
            }
        }
    }

    private func deleteNights(_ offsets: IndexSet, from list: [GameNight]) {
        for index in offsets {
            modelContext.delete(list[index])
        }
    }
}

struct GameNightRow: View {
    let gameNight: GameNight

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(gameNight.date, format: .dateTime.day().month().year().hour().minute())
                    .font(.headline)
                if let host = gameNight.host {
                    Text("Bei \(host.name)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(gameNight.status.rawValue)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.15))
                .foregroundStyle(statusColor)
                .clipShape(Capsule())
        }
    }

    var statusColor: Color {
        switch gameNight.status {
        case .planning: .orange
        case .upcoming: .blue
        case .active: .green
        case .completed: .gray
        }
    }
}
