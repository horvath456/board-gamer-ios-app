import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Dashboard", systemImage: "house.fill") {
                NavigationStack {
                    Text("Dashboard")
                        .navigationTitle("Dashboard")
                }
            }

            Tab("Spieleabende", systemImage: "calendar") {
                NavigationStack {
                    Text("Spieleabende")
                        .navigationTitle("Spieleabende")
                }
            }

            Tab("Spieler", systemImage: "person.3.fill") {
                NavigationStack {
                    PlayerListView()
                }
            }

            Tab("Einstellungen", systemImage: "gearshape.fill") {
                NavigationStack {
                    Text("Einstellungen")
                        .navigationTitle("Einstellungen")
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
