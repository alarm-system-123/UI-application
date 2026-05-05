import SwiftUI

struct SchedulesView: View {
    @Environment(SecuritySystemManager.self) private var manager
    @State private var isAdding = false
    
    // +++ Змінні для видалення +++
    @State private var isShowingDeleteAlert = false
    @State private var scheduleToDelete: ScheduleModel? = nil
    
    var body: some View {
        NavigationStack {
            List {
                if manager.schedules.isEmpty {
                    ContentUnavailableView(
                        "Немає розкладів",
                        systemImage: "calendar.badge.plus",
                        description: Text("Створіть розклад, щоб система автоматично вмикала або вимикала охорону.")
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(manager.schedules) { schedule in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(schedule.time)
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                Text(schedule.daysDisplay)
                                    .font(.caption).foregroundColor(.gray)
                            }
                            Spacer()
                            Text(scheduleActionText(schedule.action))
                                .font(.caption).bold()
                                .padding(8)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                        }
                        .padding(.vertical, 4)
                    }
                    // +++ Додаємо свайп для видалення +++
                    .onDelete { indexSet in
                        if let index = indexSet.first {
                            scheduleToDelete = manager.schedules[index]
                            isShowingDeleteAlert = true
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Розклад")
            .toolbar {
                Button { isAdding = true } label: { Image(systemName: "plus.circle.fill").font(.title2) }
            }
            .refreshable {
                await manager.fetchSchedules()
            }
            .task {
                await manager.fetchSchedules()
            }
            .sheet(isPresented: $isAdding) {
                AddScheduleSheet()
            }
            // +++ Додаємо Alert для підтвердження +++
            .alert("Видалити розклад?", isPresented: $isShowingDeleteAlert, presenting: scheduleToDelete) { schedule in
                Button("Видалити", role: .destructive) {
                    Task {
                        // Оскільки id з MongoDB є Optional (String?), ми його безпечно розгортаємо
                        if let id = schedule.id {
                            await manager.deleteSchedule(id: id)
                        }
                    }
                }
                Button("Скасувати", role: .cancel) {}
            } message: { schedule in
                Text("Ви дійсно хочете видалити розклад на \(schedule.time)?")
            }
        }
    }
    
    func scheduleActionText(_ action: String) -> String {
        switch action {
        case "arm": return "ПОВНА ОХОРОНА"
        case "partial": return "НІЧНИЙ РЕЖИМ"
        case "disarm": return "ЗНЯТО"
        default: return action.uppercased()
        }
    }
}
