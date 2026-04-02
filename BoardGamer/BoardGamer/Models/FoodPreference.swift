import SwiftData
import Foundation

enum CuisineType: String, Codable, CaseIterable {
    case italian = "Italienisch"
    case greek = "Griechisch"
    case turkish = "Türkisch"
    case asian = "Asiatisch"
    case indian = "Indisch"
    case burger = "Burger"
    case pizza = "Pizza"
    case other = "Sonstiges"
}

@Model
class FoodPreference {
    var id: UUID = UUID()
    var player: Player?
    var gameNight: GameNight?
    var cuisine: CuisineType = CuisineType.pizza
    var timestamp: Date = Date()

    init(player: Player?, gameNight: GameNight?, cuisine: CuisineType) {
        self.id = UUID()
        self.player = player
        self.gameNight = gameNight
        self.cuisine = cuisine
        self.timestamp = Date()
    }
}
