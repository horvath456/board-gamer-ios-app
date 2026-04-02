import SwiftData
import Foundation

@Model
class Vote {
    var id: UUID = UUID()
    var player: Player?
    var gameProposal: GameProposal?
    var timestamp: Date = Date()

    init(player: Player?, gameProposal: GameProposal?) {
        self.id = UUID()
        self.player = player
        self.gameProposal = gameProposal
        self.timestamp = Date()
    }
}
