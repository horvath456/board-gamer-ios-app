import SwiftData
import Foundation

struct SampleData {
    static func populate(context: ModelContext) {
        // Players
        let anna = Player(name: "Anna", address: "Musterstraße 1, Wien", hostingOrder: 0)
        let ben = Player(name: "Ben", address: "Hauptgasse 12, Wien", hostingOrder: 1)
        let clara = Player(name: "Clara", address: "Ringweg 5, Wien", hostingOrder: 2)
        let david = Player(name: "David", address: "Parkstraße 8, Wien", hostingOrder: 3)

        [anna, ben, clara, david].forEach { context.insert($0) }

        // Completed game night
        let pastDate = Calendar.current.date(byAdding: .day, value: -14, to: Date())!
        let pastNight = GameNight(date: pastDate, host: anna, status: .completed)
        context.insert(pastNight)

        let catan = GameProposal(name: "Catan", minPlayers: 3, maxPlayers: 4, proposedBy: ben, gameNight: pastNight)
        let ticket = GameProposal(name: "Ticket to Ride", minPlayers: 2, maxPlayers: 5, proposedBy: clara, gameNight: pastNight)
        [catan, ticket].forEach { context.insert($0) }

        [ben, clara, david].forEach { player in
            context.insert(Vote(player: player, gameProposal: catan))
        }
        context.insert(Vote(player: anna, gameProposal: ticket))

        context.insert(Rating(player: ben, gameNight: pastNight, hostRating: 5, foodRating: 4, overallRating: 5, comment: "Super Abend!"))
        context.insert(Rating(player: clara, gameNight: pastNight, hostRating: 4, foodRating: 5, overallRating: 4))

        // Upcoming game night
        let futureDate = Calendar.current.date(byAdding: .day, value: 5, to: Date())!
        let nextNight = GameNight(date: futureDate, host: ben, status: .upcoming)
        context.insert(nextNight)

        let azul = GameProposal(name: "Azul", minPlayers: 2, maxPlayers: 4, proposedBy: anna, gameNight: nextNight)
        let wingspan = GameProposal(name: "Wingspan", minPlayers: 1, maxPlayers: 5, proposedBy: david, gameNight: nextNight)
        [azul, wingspan].forEach { context.insert($0) }

        context.insert(Vote(player: anna, gameProposal: azul))
        context.insert(Vote(player: clara, gameProposal: azul))
        context.insert(Vote(player: david, gameProposal: wingspan))

        context.insert(Message(sender: david, gameNight: nextNight, text: "Ich bring Snacks mit!"))
        context.insert(Message(sender: anna, gameNight: nextNight, text: "Super, ich freu mich!"))

        context.insert(FoodPreference(player: anna, gameNight: nextNight, cuisine: .italian))
        context.insert(FoodPreference(player: ben, gameNight: nextNight, cuisine: .italian))
        context.insert(FoodPreference(player: david, gameNight: nextNight, cuisine: .turkish))
    }
}
