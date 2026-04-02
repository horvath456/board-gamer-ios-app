import SwiftData
import Foundation

struct HostRotation {
    /// Determines the next host based on round-robin rotation.
    /// Looks at completed/upcoming game nights and picks the player who hasn't hosted in the longest time.
    static func nextHost(players: [Player], gameNights: [GameNight]) -> Player? {
        guard !players.isEmpty else { return nil }

        let sorted = players.sorted { $0.hostingOrder < $1.hostingOrder }

        // If no game nights yet, return first player in rotation
        guard !gameNights.isEmpty else { return sorted.first }

        // Find the last host
        let sortedNights = gameNights.sorted { $0.date < $1.date }
        guard let lastHost = sortedNights.last?.host else { return sorted.first }

        // Find next player in rotation after the last host
        guard let lastIndex = sorted.firstIndex(where: { $0.id == lastHost.id }) else {
            return sorted.first
        }

        let nextIndex = (lastIndex + 1) % sorted.count
        return sorted[nextIndex]
    }

    /// Returns the hosting history as a list of (player, count) pairs, sorted by count descending.
    static func hostingCounts(players: [Player], gameNights: [GameNight]) -> [(player: Player, count: Int)] {
        var counts: [UUID: Int] = [:]
        for player in players {
            counts[player.id] = 0
        }
        for night in gameNights {
            if let hostID = night.host?.id {
                counts[hostID, default: 0] += 1
            }
        }
        return players
            .map { (player: $0, count: counts[$0.id] ?? 0) }
            .sorted { $0.count > $1.count }
    }
}
