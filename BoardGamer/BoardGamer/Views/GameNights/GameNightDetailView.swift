import SwiftUI
import SwiftData

struct GameNightDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var gameNight: GameNight
    @State private var showingAddProposal = false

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
                    ForEach(gameNight.proposals.sorted { $0.votes.count > $1.votes.count }) { proposal in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(proposal.name)
                                    .font(.headline)
                                if let by = proposal.proposedBy {
                                    Text("von \(by.name)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Label("\(proposal.votes.count)", systemImage: "hand.thumbsup.fill")
                                .font(.subheadline)
                                .foregroundStyle(.blue)
                        }
                    }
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

            if !gameNight.messages.isEmpty {
                Section("Nachrichten (\(gameNight.messages.count))") {
                    ForEach(gameNight.messages.sorted { $0.timestamp > $1.timestamp }) { message in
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
            }

            if gameNight.status == .completed && !gameNight.ratings.isEmpty {
                Section("Bewertungen") {
                    ForEach(gameNight.ratings) { rating in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(rating.player?.name ?? "Unbekannt")
                                .font(.caption)
                                .bold()
                            HStack(spacing: 16) {
                                Label("\(rating.hostRating)/5", systemImage: "person.fill")
                                Label("\(rating.foodRating)/5", systemImage: "fork.knife")
                                Label("\(rating.overallRating)/5", systemImage: "star.fill")
                            }
                            .font(.caption)
                            if let comment = rating.comment, !comment.isEmpty {
                                Text(comment)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Spieleabend")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddProposal) {
            AddGameProposalView(gameNight: gameNight)
        }
    }
}
