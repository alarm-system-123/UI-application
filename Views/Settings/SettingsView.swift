import SwiftUI

struct SettingsView: View {
    @Environment(SecuritySystemManager.self) private var manager
    @State private var isShowingAddHubSheet = false
    
    var body: some View {
        NavigationStack {
            List {
                // СЕКЦІЯ 1: Тільки список пристроїв
                Section(header: Text("Ваші пристрої"), footer: Text("Свайпніть вліво по адресу, щоб видалити його зі списку.")) {
                    ForEach(manager.availableHubs, id: \.self) { mac in
                        HStack {
                            Text(mac).font(.system(.body, design: .monospaced))
                            Spacer()
                            if manager.currentDeviceId == mac {
                                Image(systemName: "checkmark").foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            manager.currentDeviceId = mac
                        }
                    }
                    .onDelete { indexSet in
                        manager.removeHub(at: indexSet)
                    }
                }
                
                // СЕКЦІЯ 2: Тільки кнопка додавання (ніколи не зникне)
                Section {
                    Button {
                        isShowingAddHubSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Додати новий пристрій")
                        }
                        .foregroundColor(.blue)
                    }
                }
            }
            .navigationTitle("Налаштування")
            .sheet(isPresented: $isShowingAddHubSheet) {
                AddHubSheet()
            }
        }
    }
}

