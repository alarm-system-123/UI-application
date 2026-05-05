import SwiftUI

struct SensorsView: View {
    @Environment(SecuritySystemManager.self) private var manager
    @State private var selectedSensor: SensorModel? = nil
    
    @State private var isShowingDeleteAlert = false
    @State private var sensorToDelete: SensorModel? = nil
    
    var body: some View {
        NavigationStack {
            List {
                if manager.currentState == .pairingMode {
                    PairingBannerView()
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                }
                
                if manager.sensors.isEmpty {
                    ContentUnavailableView(
                        "Немає датчиків",
                        systemImage: "sensor",
                        description: Text("Система поки не виявила підключених датчиків. Натисніть + щоб додати.")
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(manager.sensors) { sensor in
                        SensorRow(sensor: sensor) {
                            selectedSensor = sensor
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    .onDelete { indexSet in
                        if let index = indexSet.first {
                            sensorToDelete = manager.sensors[index]
                            isShowingDeleteAlert = true
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Датчики")
            
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await manager.changeState(to: .pairingMode) }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                    .disabled(manager.isProcessing || manager.connectionStatus != .online)
                }
            }
            .refreshable {
                await manager.fetchSensors()
            }
            .sheet(item: $selectedSensor) { sensor in
                SensorDetailView(sensor: sensor)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
            .task {
                await manager.fetchSensors()
            }
            .alert("Видалити датчик?", isPresented: $isShowingDeleteAlert, presenting: sensorToDelete) { sensor in
                Button("Видалити", role: .destructive) {
                    Task {
                        await manager.deleteSensor(id: sensor.id)
                    }
                }
                Button("Скасувати", role: .cancel) {}
            } message: { sensor in
                Text("Ви дійсно хочете видалити датчик \"\(sensor.name)\"? Цю дію неможливо скасувати.")
            }
        }
    }
}

// Гарний банер для режиму спарення
struct PairingBannerView: View {
    var body: some View {
        HStack {
            ProgressView() // Крутілка
                .padding(.trailing, 8)
                .tint(.blue)
            
            VStack(alignment: .leading) {
                Text("Пошук нових пристроїв...")
                    .font(.headline)
                    .foregroundColor(.blue)
                Text("Увімкніть живлення нового датчика")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}
