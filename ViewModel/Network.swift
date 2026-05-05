import Foundation

extension SecuritySystemManager {
    
    @MainActor
    func changeState(to targetState: SecurityState) async {
        guard connectionStatus == .online else {
            self.errorMessage = "Немає зв'язку з контролером"
            return
        }
        
        self.isProcessing = true
        self.errorMessage = nil
        
        let endpoint: String
        switch targetState {
        case .armedFull: endpoint = "/system/\(currentDeviceId)/arm"
        case .armedPartial: endpoint = "/system/\(currentDeviceId)/partial"
        case .disarmed: endpoint = "/system/\(currentDeviceId)/disarm"
        case .pairingMode: endpoint = "/sensors/\(currentDeviceId)/register_new_sensor"
        case .unknown:
            self.isProcessing = false
            return
        }
        
        do {
            guard let url = URL(string: "\(baseURL)\(endpoint)") else {
                self.isProcessing = false
                return
            }
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                self.currentState = targetState
            } else {
                self.errorMessage = "Сервер відхилив команду"
            }
        } catch {
            self.errorMessage = "Помилка мережі"
            self.connectionStatus = .offline
        }
        
        self.isProcessing = false
    }
    
    @MainActor
    func deleteSensor(id: Int) async {
        self.isProcessing = true
        self.errorMessage = nil
        
        do {
            guard let url = URL(string: "\(baseURL)/sensors/\(currentDeviceId)/\(id)") else { return }
            var request = URLRequest(url: url)
            request.httpMethod = "DELETE"
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                self.sensors.removeAll { $0.id == id }
                print("✅ Датчик \(id) успішно видалено з UI")
            } else {
                self.errorMessage = "Помилка видалення на сервері"
            }
        } catch {
            self.errorMessage = "Помилка мережі при видаленні"
        }
        
        self.isProcessing = false
    }
    
    @MainActor
    func fetchSensors() async {
        do {
            guard let url = URL(string: "\(baseURL)/sensors/\(currentDeviceId)") else { return }
            var request = URLRequest(url: url)
            request.timeoutInterval = 5.0
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                let decodedSensors = try JSONDecoder().decode([SensorModel].self, from: data)
                self.sensors = decodedSensors
            }
        } catch {
            print("Помилка завантаження датчиків: \(error.localizedDescription)")
        }
    }
    
    @MainActor
    func renameSensor(id: Int, newName: String) async {
        self.isProcessing = true
        self.errorMessage = nil
        
        do {
            guard let url = URL(string: "\(baseURL)/sensors/\(currentDeviceId)/\(id)/config") else { return }
            var request = URLRequest(url: url)
            request.httpMethod = "PUT"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let payload = ["name": newName]
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                if let index = self.sensors.firstIndex(where: { $0.id == id }) {
                    self.sensors[index].name = newName
                }
                print("✅ Назву змінено на \(newName)")
            } else {
                self.errorMessage = "Не вдалося змінити назву"
            }
        } catch {
            self.errorMessage = "Помилка мережі"
        }
        
        self.isProcessing = false
    }
}
