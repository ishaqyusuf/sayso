import SwiftUI

struct HistoryView: View {
    @ObservedObject var controller: AppController
    @ObservedObject var history: HistoryStore
    @State private var search = ""
    @State private var copiedID: UUID?

    var body: some View {
        Group {
            if history.entries.isEmpty {
                ContentUnavailableView(
                    "No dictations yet",
                    systemImage: "waveform",
                    description: Text("Double-tap ⌘ anywhere to start dictating.")
                )
            } else {
                List(filtered) { entry in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(entry.text).textSelection(.enabled)
                        HStack {
                            Text(entry.date, format: .dateTime.month().day().hour().minute())
                            Text("· \(Int(entry.duration.rounded()))s")
                            Spacer()
                            Button(copiedID == entry.id ? "Copied" : "Copy") {
                                controller.copy(entry.text)
                                copiedID = entry.id
                            }
                            .buttonStyle(.borderless)
                            Button(role: .destructive) { history.delete(entry) } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.borderless)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .searchable(text: $search)
            }
        }
        .toolbar {
            Button("Clear All", role: .destructive) { history.clear() }
                .disabled(history.entries.isEmpty)
        }
    }

    private var filtered: [HistoryEntry] {
        guard !search.isEmpty else { return history.entries }
        return history.entries.filter { $0.text.localizedCaseInsensitiveContains(search) }
    }
}
