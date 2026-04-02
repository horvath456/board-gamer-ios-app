import SwiftUI
import SwiftData

struct RatingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""

    let gameNight: GameNight

    @State private var hostRating = 3
    @State private var foodRating = 3
    @State private var overallRating = 3
    @State private var comment = ""

    var currentPlayer: Player? {
        players.first { $0.id.uuidString == currentPlayerID }
    }

    var alreadyRated: Bool {
        guard let player = currentPlayer else { return false }
        return gameNight.ratings.contains { $0.player?.id == player.id }
    }

    var body: some View {
        NavigationStack {
            Form {
                if alreadyRated {
                    Section {
                        Label("Du hast diesen Abend bereits bewertet.", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                } else if currentPlayer == nil {
                    Section {
                        Label("Bitte zuerst in den Einstellungen einen Spieler auswählen.",
                              systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                    }
                } else {
                    Section("Bewertung") {
                        StarRatingView(label: "Gastgeber:in", rating: $hostRating)
                        StarRatingView(label: "Essen", rating: $foodRating)
                        StarRatingView(label: "Gesamteindruck", rating: $overallRating)
                    }

                    Section("Kommentar (optional)") {
                        TextField("Wie war der Abend?", text: $comment, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
            }
            .navigationTitle("Bewertung")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveRating()
                    }
                    .disabled(currentPlayer == nil || alreadyRated)
                }
            }
        }
    }

    private func saveRating() {
        let rating = Rating(
            player: currentPlayer,
            gameNight: gameNight,
            hostRating: hostRating,
            foodRating: foodRating,
            overallRating: overallRating,
            comment: comment.isEmpty ? nil : comment
        )
        modelContext.insert(rating)
        dismiss()
    }
}
