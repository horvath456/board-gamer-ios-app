import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(sort: \GameNight.date) private var gameNights: [GameNight]
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""

    var nextGameNight: GameNight? {
        gameNights.first { $0.status != .completed }
    }

    var nextHost: Player? {
        HostRotation.nextHost(players: players, gameNights: gameNights)
    }

    var currentPlayer: Player? {
        players.first { $0.id.uuidString == currentPlayerID }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let night = nextGameNight {
                    NextGameNightCard(gameNight: night)
                } else {
                    noUpcomingCard
                }

                if let host = nextHost {
                    rotationCard(host: host)
                }

                if !gameNights.isEmpty {
                    statsCard
                }

                if gameNights.contains(where: { $0.status == .completed && !$0.ratings.isEmpty }) {
                    NavigationLink {
                        ReviewStatsView()
                    } label: {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .font(.title2)
                                .foregroundStyle(.purple)
                            VStack(alignment: .leading) {
                                Text("Bewertungsstatistiken")
                                    .font(.subheadline)
                                    .bold()
                                Text("Durchschnitte & Ranking anzeigen")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle(greeting)
    }

    var greeting: String {
        if let name = currentPlayer?.name {
            return "Hallo, \(name)!"
        }
        return "Dashboard"
    }

    var noUpcomingCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("Kein Spieleabend geplant")
                .font(.headline)
            Text("Erstelle einen neuen Termin im Tab \"Spieleabende\".")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    func rotationCard(host: Player) -> some View {
        HStack {
            Image(systemName: "arrow.trianglehead.2.counterclockwise.rotate.90")
                .font(.title2)
                .foregroundStyle(.orange)
            VStack(alignment: .leading) {
                Text("Nächste:r Gastgeber:in")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(host.name)
                    .font(.headline)
            }
            Spacer()
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    var statsCard: some View {
        HStack(spacing: 24) {
            StatItem(
                title: "Abende",
                value: "\(gameNights.count)",
                icon: "calendar"
            )
            StatItem(
                title: "Spieler",
                value: "\(players.count)",
                icon: "person.3"
            )
            StatItem(
                title: "Abgeschlossen",
                value: "\(gameNights.filter { $0.status == .completed }.count)",
                icon: "checkmark.circle"
            )
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
            Text(value)
                .font(.title2)
                .bold()
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct NextGameNightCard: View {
    let gameNight: GameNight

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "gamecontroller.fill")
                    .foregroundStyle(.blue)
                Text("Nächster Spieleabend")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(gameNight.status.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.blue.opacity(0.15))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
            }

            Text(gameNight.date, format: .dateTime.weekday(.wide).day().month().hour().minute())
                .font(.title2)
                .bold()

            if let host = gameNight.host {
                HStack {
                    Image(systemName: "person.fill")
                    Text(host.name)
                }
                .font(.subheadline)

                HStack {
                    Image(systemName: "mappin")
                    Text(host.address)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            if !gameNight.proposals.isEmpty {
                Divider()
                HStack {
                    Image(systemName: "dice.fill")
                    Text("\(gameNight.proposals.count) Spielvorschläge")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
