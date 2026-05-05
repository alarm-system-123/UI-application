import SwiftUI
import SwiftData

@main
struct IOT_applicationApp: App {
    @State private var manager = SecuritySystemManager()
    @Environment(\.scenePhase) var scenePhase
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(manager)
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .active {
                manager.connectWebSocket()
            } else if newPhase == .background {
                manager.disconnectWebSocket()
            }
        }
    }
}
