import SwiftUI
import SafariServices

struct DeliveryMenuView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var gameNight: GameNight
    @State private var deliveryName = ""
    @State private var deliveryURL = ""
    @State private var showingSafari = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Lieferdienst einrichten") {
                    TextField("Name des Lieferdienstes", text: $deliveryName)
                    TextField("URL zum Menü", text: $deliveryURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Button("Speichern") {
                        gameNight.deliveryServiceName = deliveryName.isEmpty ? nil : deliveryName
                        gameNight.deliveryServiceURL = deliveryURL.isEmpty ? nil : deliveryURL
                    }
                    .disabled(deliveryName.isEmpty && deliveryURL.isEmpty)
                }

                if let name = gameNight.deliveryServiceName, !name.isEmpty {
                    Section("Aktueller Lieferdienst") {
                        LabeledContent("Name", value: name)
                        if let urlString = gameNight.deliveryServiceURL, !urlString.isEmpty {
                            Button {
                                showingSafari = true
                            } label: {
                                Label("Menü öffnen", systemImage: "safari.fill")
                            }
                        }
                    }
                }

                Section("Hinweis") {
                    Text("Der/die Gastgeber:in trägt hier den Lieferdienst ein. Alle Spieler:innen können dann das Menü ansehen und ihre Bestellung per Nachricht übermitteln.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Lieferdienst")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
            .onAppear {
                deliveryName = gameNight.deliveryServiceName ?? ""
                deliveryURL = gameNight.deliveryServiceURL ?? ""
            }
            .sheet(isPresented: $showingSafari) {
                if let urlString = gameNight.deliveryServiceURL,
                   let url = URL(string: urlString) {
                    SafariView(url: url)
                }
            }
        }
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
