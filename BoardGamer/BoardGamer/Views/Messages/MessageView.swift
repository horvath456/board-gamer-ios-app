import SwiftUI
import SwiftData

struct MessageView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Player.hostingOrder) private var players: [Player]
    @AppStorage("currentPlayerID") private var currentPlayerID: String = ""

    let gameNight: GameNight

    @State private var messageText = ""

    var currentPlayer: Player? {
        players.first { $0.id.uuidString == currentPlayerID }
    }

    var sortedMessages: [Message] {
        gameNight.messages.sorted { $0.timestamp < $1.timestamp }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if sortedMessages.isEmpty {
                    Spacer()
                    ContentUnavailableView(
                        "Keine Nachrichten",
                        systemImage: "bubble.left.and.bubble.right",
                        description: Text("Schreibe die erste Nachricht.")
                    )
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(sortedMessages) { message in
                                MessageBubble(
                                    message: message,
                                    isOwn: message.sender?.id == currentPlayer?.id
                                )
                            }
                        }
                        .padding()
                    }
                }

                Divider()
                messageInput
            }
            .navigationTitle("Nachrichten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
    }

    var messageInput: some View {
        HStack(spacing: 8) {
            TextField("Nachricht...", text: $messageText)
                .textFieldStyle(.roundedBorder)

            Button {
                sendMessage()
            } label: {
                Image(systemName: "paperplane.fill")
            }
            .disabled(messageText.trimmingCharacters(in: .whitespaces).isEmpty || currentPlayer == nil)
        }
        .padding()
    }

    private func sendMessage() {
        guard let player = currentPlayer else { return }
        let trimmed = messageText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let message = Message(sender: player, gameNight: gameNight, text: trimmed)
        modelContext.insert(message)
        messageText = ""
    }
}

struct MessageBubble: View {
    let message: Message
    let isOwn: Bool

    var body: some View {
        HStack {
            if isOwn { Spacer(minLength: 40) }
            VStack(alignment: isOwn ? .trailing : .leading, spacing: 2) {
                if !isOwn {
                    Text(message.sender?.name ?? "Unbekannt")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(message.text)
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(isOwn ? .blue : Color(.systemGray5))
                    .foregroundStyle(isOwn ? .white : .primary)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                Text(message.timestamp, format: .dateTime.hour().minute())
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            if !isOwn { Spacer(minLength: 40) }
        }
    }
}
