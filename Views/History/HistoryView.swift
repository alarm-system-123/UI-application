import SwiftUI

struct HistoryView: View {
    @Environment(SecuritySystemManager.self) private var manager
    
    var body: some View {
        NavigationStack {
            List {
                if manager.events.isEmpty {
                    ContentUnavailableView(
                        "Історія порожня",
                        systemImage: "list.bullet.clipboard",
                        description: Text("Тут будуть відображатися всі події вашої системи.")
                    )
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(manager.events) { event in
                        EventRow(event: event)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Історія")
            .refreshable {
                await manager.fetchEvents()
            }
            .task {
                await manager.fetchEvents()
            }
        }
    }
}
