import Foundation

extension SecuritySystemManager {
    @MainActor
    func addNewHub(macAddress: String, password: String) async -> Bool {
        self.isProcessing = true
        self.errorMessage = nil
        
        guard let url = URL(string: "\(baseURL)/system/register_hub") else {
            self.errorMessage = "Помилка URL"
            self.isProcessing = false
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload: [String: String] = [
            "mac_address": macAddress,
            "password": password
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                if !availableHubs.contains(macAddress) {
                    availableHubs.append(macAddress)
                }
                
                self.currentDeviceId = macAddress
                self.isProcessing = false
                return true
            } else {
                self.errorMessage = "Неправильний MAC-адрес або пароль"
            }
        } catch {
            self.errorMessage = "Помилка мережі при додаванні хаба"
        }
        
        if !self.availableHubs.contains(macAddress) {
            self.availableHubs.append(macAddress)
        }
        self.currentDeviceId = macAddress
        
        self.isProcessing = false
        return false
        
        
    }
}
