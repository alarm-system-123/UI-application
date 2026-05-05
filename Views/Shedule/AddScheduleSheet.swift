import SwiftUI

struct AddScheduleSheet: View {
    @Environment(SecuritySystemManager.self) private var manager
    @Environment(\.dismiss) var dismiss
    @State private var selectedTime = Date()
    @State private var selectedAction = "arm"
    @State private var selectedDays = Set<Int>()
    
    let days = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Нд"]
    
    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Час", selection: $selectedTime, displayedComponents: .hourAndMinute)
                
                Picker("Дія", selection: $selectedAction) {
                    Text("Повна охорона").tag("arm")
                    Text("Нічний режим").tag("partial")
                    Text("Зняти").tag("disarm")
                }
                
                Section("Дні тижня") {
                    HStack {
                        ForEach(0..<7, id: \.self) { index in
                            Text(days[index])
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .frame(height: 35)
                                .background(selectedDays.contains(index) ? Color.blue : Color.gray.opacity(0.2))
                                .foregroundColor(selectedDays.contains(index) ? .white : .primary)
                                .clipShape(Circle())
                                .onTapGesture {
                                    if selectedDays.contains(index) {
                                        selectedDays.remove(index)
                                    } else {
                                        selectedDays.insert(index)
                                    }
                                }
                        }
                    }
                }
            }
            .navigationTitle("Новий розклад")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Додати") {
                        let formatter = DateFormatter()
                        formatter.dateFormat = "HH:mm"
                        let timeString = formatter.string(from: selectedTime)
                        
                        Task {
                            await manager.addSchedule(time: timeString, days: Array(selectedDays), action: selectedAction)
                            dismiss()
                        }
                    }
                    .disabled(selectedDays.isEmpty)
                }
            }
        }
    }
}
