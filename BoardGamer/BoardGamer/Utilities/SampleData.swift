import SwiftData
import Foundation

struct SampleData {
    static func populate(context: ModelContext) {
        // Players
        let anna = Player(name: "Anna", address: "Neubaugasse 7, 1070 Wien", hostingOrder: 0)
        let ben = Player(name: "Ben", address: "Zollergasse 12, 1070 Wien", hostingOrder: 1)
        let clara = Player(name: "Clara", address: "Schottenfeldgasse 5, 1070 Wien", hostingOrder: 2)
        let david = Player(name: "David", address: "Lindengasse 8, 1070 Wien", hostingOrder: 3)

        context.insert(anna)
        context.insert(ben)
        context.insert(clara)
        context.insert(david)
        try? context.save()

        // Completed game night
        let pastDate = Calendar.current.date(byAdding: .day, value: -14, to: Date())!
        let pastNight = GameNight(date: pastDate, host: anna, status: .completed)
        context.insert(pastNight)

        let futureDate = Calendar.current.date(byAdding: .day, value: 5, to: Date())!
        let nextNight = GameNight(date: futureDate, host: ben, status: .upcoming)
        context.insert(nextNight)
        try? context.save()

        // Proposals for past night
        let catan = GameProposal(name: "Catan", minPlayers: 3, maxPlayers: 4, proposedBy: ben, gameNight: pastNight)
        let ticket = GameProposal(name: "Ticket to Ride", minPlayers: 2, maxPlayers: 5, proposedBy: clara, gameNight: pastNight)
        context.insert(catan)
        context.insert(ticket)

        // Proposals for next night
        let azul = GameProposal(name: "Azul", minPlayers: 2, maxPlayers: 4, proposedBy: anna, gameNight: nextNight)
        let wingspan = GameProposal(name: "Wingspan", minPlayers: 1, maxPlayers: 5, proposedBy: david, gameNight: nextNight)
        context.insert(azul)
        context.insert(wingspan)
        try? context.save()

        // Votes for past night
        context.insert(Vote(player: ben, gameProposal: catan))
        context.insert(Vote(player: clara, gameProposal: catan))
        context.insert(Vote(player: david, gameProposal: catan))
        context.insert(Vote(player: anna, gameProposal: ticket))

        // Votes for next night
        context.insert(Vote(player: anna, gameProposal: azul))
        context.insert(Vote(player: clara, gameProposal: azul))
        context.insert(Vote(player: david, gameProposal: wingspan))
        try? context.save()

        // Ratings for past night
        context.insert(Rating(player: ben, gameNight: pastNight, hostRating: 5, foodRating: 4, overallRating: 5, comment: "Super Abend!"))
        context.insert(Rating(player: clara, gameNight: pastNight, hostRating: 4, foodRating: 5, overallRating: 4))
        context.insert(Rating(player: david, gameNight: pastNight, hostRating: 5, foodRating: 3, overallRating: 4, comment: "Catan war spannend"))

        // Game ratings for past night
        context.insert(GameRating(player: ben, gameNight: pastNight, gameName: "Catan", rating: 5))
        context.insert(GameRating(player: clara, gameNight: pastNight, gameName: "Catan", rating: 4))
        context.insert(GameRating(player: david, gameNight: pastNight, gameName: "Catan", rating: 5))

        // Messages for next night
        context.insert(Message(sender: david, gameNight: nextNight, text: "Ich bring Snacks mit!"))
        context.insert(Message(sender: anna, gameNight: nextNight, text: "Super, ich freu mich!"))
        context.insert(Message(sender: ben, gameNight: nextNight, text: "Pizza oder Sushi?"))

        // Food preferences for next night
        context.insert(FoodPreference(player: anna, gameNight: nextNight, cuisine: .italian))
        context.insert(FoodPreference(player: ben, gameNight: nextNight, cuisine: .italian))
        context.insert(FoodPreference(player: david, gameNight: nextNight, cuisine: .turkish))

        try? context.save()
    }
}
