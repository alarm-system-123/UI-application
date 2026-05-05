import SwiftUI

struct SensorDetailView: View {
    @Environment(SecuritySystemManager.self) private var manager
    let sensor: SensorModel
    
    @State private var isShowingRenameAlert = false
    @State private var newSensorName = ""
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Загальна інформація")) {
                    DetailRow(title: "ID", value: "\(sensor.id)")
                    
                    Button {
                        newSensorName = sensor.name // Підставляємо поточну назву у поле
                        isShowingRenameAlert = true
                    } label: {
                        HStack {
                            Text("Назва")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(sensor.name)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            Image(systemName: "pencil") // Іконка олівця
                                .foregroundColor(.blue)
                        }
                    }
                    
                    DetailRow(title: "Тип", value: sensor.typeName)
                }
                
                Section(header: Text("Статус")) {
                    DetailRow(title: "Поточний стан", value: sensor.stateDescription)
                        .foregroundColor(sensor.state == true ? .red : .primary)
                    DetailRow(title: "Зв'язок", value: sensor.online ? "В мережі" : "Офлайн")
                }
                
                Section(header: Text("Технічні дані")) {
                    DetailRow(title: "MAC-адреса", value: sensor.mac)
                        .font(.system(.body, design: .monospaced))
                    DetailRow(title: "Напруга батареї", value: String(format: "%.2f V", sensor.bat))
                    DetailRow(title: "Заряд", value: "\(sensor.batteryPercentage)%")
                }
            }
            .navigationTitle("Деталі датчика")
            .navigationBarTitleDisplayMode(.inline)
            
            .alert("Змінити назву", isPresented: $isShowingRenameAlert) {
                TextField("Нова назва", text: $newSensorName)
                
                Button("Зберегти") {
                    // Якщо назва не порожня і дійсно змінилась
                    if !newSensorName.isEmpty && newSensorName != sensor.name {
                        Task {
                            await manager.renameSensor(id: sensor.id, newName: newSensorName)
                        }
                    }
                }
                
                Button("Скасувати", role: .cancel) { }
            } message: {
                Text("Введіть нову назву для датчика (наприклад, 'Кухня' або 'Вхідні двері').")
            }
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}
