import SwiftUI

struct ContentView: View {
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""

    var body: some View {
        TabView {
            Tab("Dashboard", systemImage: "house.fill") {
                NavigationStack {
                    DashboardView()
                }
            }

            Tab("Spieleabende", systemImage: "calendar") {
                NavigationStack {
                    GameNightListView()
                }
            }

            Tab("Spieler", systemImage: "person.3.fill") {
                NavigationStack {
                    PlayerListView()
                }
            }

            Tab("Einstellungen", systemImage: "gearshape.fill") {
                NavigationStack {
                    SettingsView()
                }
            }
        }
        .tint(.blue)
        .overlay {
            if currentPlayerID.isEmpty {
                firstLaunchOverlay
            }
        }
    }

    var firstLaunchOverlay: some View {
        VStack(spacing: 20) {
            Image(systemName: "dice.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue)

            Text("Willkommen bei Board Gamer!")
                .font(.title2)
                .bold()

            Text("Lege zuerst Spieler an und wähle dann in den Einstellungen deinen Namen aus.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .allowsHitTesting(false)
    }
}

#Preview {
    ContentView()
}
