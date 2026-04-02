import SwiftData
import Foundation

@Model
class Message {
    var id: UUID = UUID()
    var sender: Player?
    var gameNight: GameNight?
    var text: String = ""
    var timestamp: Date = Date()

    init(sender: Player?, gameNight: GameNight?, text: String) {
        self.id = UUID()
        self.sender = sender
        self.gameNight = gameNight
        self.text = text
        self.timestamp = Date()
    }
}
