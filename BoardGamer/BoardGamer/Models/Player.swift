import SwiftData
import Foundation

@Model
class Player {
    var id: UUID = UUID()
    var name: String = ""
    var address: String = ""
    var hostingOrder: Int = 0

    init(name: String, address: String, hostingOrder: Int = 0) {
        self.id = UUID()
        self.name = name
        self.address = address
        self.hostingOrder = hostingOrder
    }
}
