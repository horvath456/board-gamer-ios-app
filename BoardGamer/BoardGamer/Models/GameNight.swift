import SwiftData
import Foundation

enum GameNightStatus: String, Codable, CaseIterable {
    case planning = "Planung"
    case upcoming = "Anstehend"
    case active = "Aktiv"
    case completed = "Abgeschlossen"
}

@Model
class GameNight {
    var id: UUID = UUID()
    var date: Date = Date()
    var host: Player?
    var status: GameNightStatus = GameNightStatus.planning
    var selectedCuisine: String?
    var deliveryServiceName: String?
    var deliveryServiceURL: String?
    var foodVoteDeadline: Date?

    @Relationship(deleteRule: .cascade, inverse: \GameProposal.gameNight)
    var proposals: [GameProposal] = []

    @Relationship(deleteRule: .cascade, inverse: \Rating.gameNight)
    var ratings: [Rating] = []

    @Relationship(deleteRule: .cascade, inverse: \Message.gameNight)
    var messages: [Message] = []

    @Relationship(deleteRule: .cascade, inverse: \FoodPreference.gameNight)
    var foodPreferences: [FoodPreference] = []

    @Relationship(deleteRule: .cascade, inverse: \GameRating.gameNight)
    var gameRatings: [GameRating] = []

    init(date: Date, host: Player?, status: GameNightStatus = .planning) {
        self.id = UUID()
        self.date = date
        self.host = host
        self.status = status
    }
}
