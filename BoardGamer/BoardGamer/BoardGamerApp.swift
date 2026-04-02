import SwiftUI
import SwiftData

@main
struct BoardGamerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    NotificationManager.requestPermission()
                }
        }
        .modelContainer(for: [
            Player.self,
            GameNight.self,
            GameProposal.self,
            Vote.self,
            Rating.self,
            Message.self,
            FoodPreference.self,
            GameRating.self
        ])
    }
}
