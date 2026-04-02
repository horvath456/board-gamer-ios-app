import SwiftUI
import SwiftData

struct GameNightDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""
    @Bindable var gameNight: GameNight
    @State private var showingAddProposal = false
    @State private var showingRating = false
    @State private var showingMessages = false
    @State private var showingFoodPreference = false
    @State private var showingCuisineResult = false
    @State private var showingDeliveryMenu = false

    var currentPlayer: Player? {
        players.first { $0.id.uuidString == currentPlayerID }
    }

    var body: some View {
        List {
            Section("Details") {
                LabeledContent("Datum") {
                    Text(gameNight.date, format: .dateTime.day().month().year().hour().minute())
                }
                if let host = gameNight.host {
                    LabeledContent("Gastgeber:in", value: host.name)
                    LabeledContent("Ort", value: host.address)
                }
                Picker("Status", selection: $gameNight.status) {
                    ForEach(GameNightStatus.allCases, id: \.self) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
            }

            Section {
                if gameNight.proposals.isEmpty {
                    Text("Noch keine Vorschläge")
                        .foregroundStyle(.secondary)
                } else {
                    let sorted = gameNight.proposals.sorted { $0.votes.count > $1.votes.count }
                    let maxVotes = sorted.first?.votes.count ?? 0
                    ForEach(sorted) { proposal in
                        ProposalRow(
                            proposal: proposal,
                            currentPlayer: currentPlayer,
                            totalPlayers: players.count,
                            isLeading: proposal.votes.count == maxVotes && maxVotes > 0,
                            onVote: { toggleVote(for: proposal) }
                        )
                    }
                    .onDelete(perform: deleteProposals)
                }

                if gameNight.status != .completed {
                    Button {
                        showingAddProposal = true
                    } label: {
                        Label("Spiel vorschlagen", systemImage: "plus.circle.fill")
                    }
                }
            } header: {
                Text("Spielvorschläge (\(gameNight.proposals.count))")
            }

            Section("Nachrichten (\(gameNight.messages.count))") {
                if !gameNight.messages.isEmpty {
                    ForEach(gameNight.messages.sorted { $0.timestamp > $1.timestamp }.prefix(3)) { message in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(message.sender?.name ?? "Unbekannt")
                                    .font(.caption)
                                    .bold()
                                Spacer()
                                Text(message.timestamp, format: .dateTime.hour().minute())
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Text(message.text)
                                .font(.subheadline)
                        }
                    }
                }

                Button {
                    showingMessages = true
                } label: {
                    Label(gameNight.messages.isEmpty ? "Nachricht senden" : "Alle Nachrichten",
                          systemImage: "bubble.left.fill")
                }
            }

            if gameNight.status != .completed {
                Section("Essen") {
                    if !gameNight.foodPreferences.isEmpty {
                        let topCuisine = topCuisineResult
                        if let top = topCuisine {
                            Label("Favorit: \(top.rawValue)", systemImage: "fork.knife")
                                .font(.subheadline)
                        }
                        Text("\(gameNight.foodPreferences.count) Stimme\(gameNight.foodPreferences.count == 1 ? "" : "n") abgegeben")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        showingFoodPreference = true
                    } label: {
                        Label("Essensrichtung wählen", systemImage: "menucard.fill")
                    }

                    if !gameNight.foodPreferences.isEmpty {
                        Button {
                            showingCuisineResult = true
                        } label: {
                            Label("Ergebnis anzeigen", systemImage: "chart.bar.fill")
                        }
                    }

                    Button {
                        showingDeliveryMenu = true
                    } label: {
                        if let name = gameNight.deliveryServiceName, !name.isEmpty {
                            Label("Lieferdienst: \(name)", systemImage: "bag.fill")
                        } else {
                            Label("Lieferdienst einrichten", systemImage: "bag.fill")
                        }
                    }
                }
            }

            if gameNight.status == .completed {
                Section("Bewertungen") {
                    if gameNight.ratings.isEmpty {
                        Text("Noch keine Bewertungen")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(gameNight.ratings) { rating in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(rating.player?.name ?? "Unbekannt")
                                    .font(.subheadline)
                                    .bold()
                                HStack(spacing: 16) {
                                    VStack(spacing: 2) {
                                        Image(systemName: "person.fill")
                                            .font(.caption2)
                                        StarDisplayView(rating: rating.hostRating)
                                    }
                                    VStack(spacing: 2) {
                                        Image(systemName: "fork.knife")
                                            .font(.caption2)
                                        StarDisplayView(rating: rating.foodRating)
                                    }
                                    VStack(spacing: 2) {
                                        Image(systemName: "star.fill")
                                            .font(.caption2)
                                        StarDisplayView(rating: rating.overallRating)
                                    }
                                }
                                .foregroundStyle(.secondary)
                                if let comment = rating.comment, !comment.isEmpty {
                                    Text("\"\(comment)\"")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .italic()
                                }
                            }
                        }
                    }

                    Button {
                        showingRating = true
                    } label: {
                        Label("Abend bewerten", systemImage: "star.circle.fill")
                    }
                }
            }
        }
        .navigationTitle("Spieleabend")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddProposal) {
            AddGameProposalView(gameNight: gameNight)
        }
        .sheet(isPresented: $showingRating) {
            RatingView(gameNight: gameNight)
        }
        .sheet(isPresented: $showingMessages) {
            MessageView(gameNight: gameNight)
        }
        .sheet(isPresented: $showingFoodPreference) {
            FoodPreferenceView(gameNight: gameNight)
        }
        .sheet(isPresented: $showingCuisineResult) {
            CuisineResultView(gameNight: gameNight)
        }
        .sheet(isPresented: $showingDeliveryMenu) {
            DeliveryMenuView(gameNight: gameNight)
        }
    }

    var topCuisineResult: CuisineType? {
        var counts: [CuisineType: Int] = [:]
        for pref in gameNight.foodPreferences {
            counts[pref.cuisine, default: 0] += 1
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }

    private func toggleVote(for proposal: GameProposal) {
        guard let player = currentPlayer else { return }

        if let existingVote = proposal.votes.first(where: { $0.player?.id == player.id }) {
            modelContext.delete(existingVote)
        } else {
            let vote = Vote(player: player, gameProposal: proposal)
            modelContext.insert(vote)
        }
    }

    private func deleteProposals(_ offsets: IndexSet) {
        let sorted = gameNight.proposals.sorted { $0.votes.count > $1.votes.count }
        for index in offsets {
            modelContext.delete(sorted[index])
        }
    }
}

struct ProposalRow: View {
    let proposal: GameProposal
    let currentPlayer: Player?
    let totalPlayers: Int
    let isLeading: Bool
    let onVote: () -> Void

    var hasVoted: Bool {
        guard let player = currentPlayer else { return false }
        return proposal.votes.contains { $0.player?.id == player.id }
    }

    var voteRatio: Double {
        guard totalPlayers > 0 else { return 0 }
        return Double(proposal.votes.count) / Double(totalPlayers)
    }

    var voterNames: String {
        proposal.votes.compactMap { $0.player?.name }.joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        if isLeading && proposal.votes.count > 0 {
                            Image(systemName: "trophy.fill")
                                .foregroundStyle(.yellow)
                                .font(.caption)
                        }
                        Text(proposal.name)
                            .font(.headline)
                    }
                    HStack(spacing: 8) {
                        if let by = proposal.proposedBy {
                            Text("von \(by.name)")
                        }
                        if let min = proposal.minPlayers, let max = proposal.maxPlayers {
                            Text("\(min)-\(max) Spieler")
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: onVote) {
                    HStack(spacing: 4) {
                        Image(systemName: hasVoted ? "hand.thumbsup.fill" : "hand.thumbsup")
                        Text("\(proposal.votes.count)")
                    }
                    .foregroundStyle(hasVoted ? .white : .blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(hasVoted ? .blue : .blue.opacity(0.15))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            ProgressView(value: voteRatio)
                .tint(isLeading ? .blue : .gray)

            if !voterNames.isEmpty {
                Text(voterNames)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
