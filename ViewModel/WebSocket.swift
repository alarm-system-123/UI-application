import Foundation

extension SecuritySystemManager {
    
    func connectWebSocket() {
        
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        
        guard webSocketTask == nil else { return }
        
        webSocketTask = URLSession.shared.webSocketTask(with: wsURL)
        webSocketTask?.resume()
        
        DispatchQueue.main.async {
            self.errorMessage = "Синхронізація з хабом..."
        }
        
        print("🔗 WebSocket: Підключення розпочато...")
        receiveWebSocketMessage()
    }
    
    func disconnectWebSocket() {
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        webSocketTask = nil
        
        DispatchQueue.main.async { self.connectionStatus = .offline }
        print("🛑 WebSocket: Відключено")
    }
    
    private func receiveWebSocketMessage() {
        webSocketTask?.receive { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self.parseWebSocketData(text)
                default:
                    break
                }
                self.receiveWebSocketMessage()
                
            case .failure(let error):
                print("❌ WebSocket Помилка: \(error.localizedDescription)")
                
                DispatchQueue.main.async {
                    self.connectionStatus = .offline
                }
                self.webSocketTask = nil
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    print("🔄 WebSocket: Спроба перепідключення...")
                    self.connectWebSocket()
                }
            }
        }
    }
    
    private func parseWebSocketData(_ text: String) {
            guard let data = text.data(using: .utf8) else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let event = json["event"] as? String {
                    
                    DispatchQueue.main.async {
                        
                        if event == "initial_state" || event == "system_update" {
                            if let systemDict = json["system_state"] as? [String: Any] {
                                
                                if let modeString = systemDict["mode"] as? String {
                                    let safeModeString = (modeString == "armed_partial") ? "partial" : modeString
                                    
                                    self.currentState = SecurityState(rawValue: safeModeString) ?? .unknown
                                }
                                
                                if let hubStatus = systemDict["gateway_status"] as? String {
                                    if hubStatus == "online" {
                                        self.connectionStatus = .online
                                        self.errorMessage = nil
                                    } else {
                                        self.connectionStatus = .offline
                                        self.errorMessage = "Контролер відключений від мережі"
                                    }
                                }
                            }
                        }
                        
                        if event == "initial_state" || event == "sensor_update" {
                            if let sensorsArray = json["sensors"] as? [[String: Any]] {
                                if let sensorsData = try? JSONSerialization.data(withJSONObject: sensorsArray),
                                   let decodedSensors = try? JSONDecoder().decode([SensorModel].self, from: sensorsData) {
                                    self.sensors = decodedSensors
                                }
                            }
                        }
                    }
                }
            } catch {
                print("❌ Помилка парсингу WebSocket JSON: \(error.localizedDescription)")
            }
        }
}
