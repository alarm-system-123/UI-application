import SwiftUI
import Foundation

@Observable
class SecuritySystemManager {
    var currentState: SecurityState = .unknown
    var connectionStatus: ConnectionStatus = .offline
    var isProcessing: Bool = false
    var errorMessage: String? = nil
    var sensors: [SensorModel] = []
    var schedules: [ScheduleModel] = []
    var events: [EventModel] = []
    let baseURL = "http://192.168.0.199:8000"
    
    var webSocketTask: URLSessionWebSocketTask?
    
    var wsURL: URL {
        URL(string: "ws://192.168.0.199:8000/ws/state/\(currentDeviceId)")!
    }
    var availableHubs: [String] = [] {
            didSet {
                UserDefaults.standard.set(availableHubs, forKey: "saved_hubs")
            }
        }
        
    var currentDeviceId: String = "" {
        didSet {
            UserDefaults.standard.set(currentDeviceId, forKey: "selected_hub")
            
            if !currentDeviceId.isEmpty {
                Task {
                    await fetchSensors()
                    await fetchSchedules()
                    await fetchEvents()
                    await connectWebSocket()
                }
            } else {
                self.sensors = []
                self.events = []
            }
        }
    }
    
    init() {
        let savedHubs = UserDefaults.standard.stringArray(forKey: "saved_hubs") ?? []
        self.availableHubs = savedHubs

        let savedSelectedHub = UserDefaults.standard.string(forKey: "selected_hub")

        if let hub = savedSelectedHub, savedHubs.contains(hub) {
            self.currentDeviceId = hub
        } else {
            self.currentDeviceId = savedHubs.first ?? ""
        }
    }
    
    func removeHub(at offsets: IndexSet) {
        availableHubs.remove(atOffsets: offsets)
        
        if availableHubs.isEmpty {
            currentDeviceId = ""
        } else if !availableHubs.contains(currentDeviceId) {
            currentDeviceId = availableHubs.first!
        }
    }
}
