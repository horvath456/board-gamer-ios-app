import SwiftData
import Foundation

@Model
class GameProposal {
    var id: UUID = UUID()
    var name: String = ""
    var minPlayers: Int?
    var maxPlayers: Int?
    var proposedBy: Player?
    var gameNight: GameNight?

    @Relationship(deleteRule: .cascade, inverse: \Vote.gameProposal)
    var votes: [Vote] = []

    init(name: String, minPlayers: Int? = nil, maxPlayers: Int? = nil, proposedBy: Player?, gameNight: GameNight?) {
        self.id = UUID()
        self.name = name
        self.minPlayers = minPlayers
        self.maxPlayers = maxPlayers
        self.proposedBy = proposedBy
        self.gameNight = gameNight
    }
}
