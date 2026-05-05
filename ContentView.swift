import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(SecuritySystemManager.self) private var manager

    var body: some View {
        TabView {
            
            SecurityControlView()
                .tabItem {
                    Label("Керування", systemImage: "shield.fill")
                }
            
            SensorsView()
                    .tabItem {
                        Label("Датчики", systemImage: "sensor.tag.radiowaves.forward")
                    }
            SchedulesView()
                .tabItem {
                    Label("Розклад", systemImage: "calendar")
                }
            HistoryView()
                .tabItem {
                    Label("Історія", systemImage: "list.bullet.clipboard")
                }
            SettingsView()
                .tabItem {
                    Label("Налаштування", systemImage: "gearshape.fill")
                }
        }
        .tint(.blue)
    }
}

#Preview {
    ContentView()
        .environment(SecuritySystemManager())
}
