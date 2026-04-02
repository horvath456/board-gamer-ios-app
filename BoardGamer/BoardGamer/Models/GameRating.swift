import SwiftData
import Foundation

@Model
class GameRating {
    var id: UUID = UUID()
    var player: Player?
    var gameNight: GameNight?
    var gameName: String = ""
    var rating: Int = 3
    var timestamp: Date = Date()

    init(player: Player?, gameNight: GameNight?, gameName: String, rating: Int) {
        self.id = UUID()
        self.player = player
        self.gameNight = gameNight
        self.gameName = gameName
        self.rating = rating
        self.timestamp = Date()
    }
}
