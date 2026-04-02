import SwiftData
import Foundation

@Model
class Rating {
    var id: UUID = UUID()
    var player: Player?
    var gameNight: GameNight?
    var hostRating: Int = 3
    var foodRating: Int = 3
    var overallRating: Int = 3
    var comment: String?
    var timestamp: Date = Date()

    init(player: Player?, gameNight: GameNight?, hostRating: Int, foodRating: Int, overallRating: Int, comment: String? = nil) {
        self.id = UUID()
        self.player = player
        self.gameNight = gameNight
        self.hostRating = hostRating
        self.foodRating = foodRating
        self.overallRating = overallRating
        self.comment = comment
        self.timestamp = Date()
    }
}
