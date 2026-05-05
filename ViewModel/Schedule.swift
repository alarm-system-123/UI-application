import Foundation

extension SecuritySystemManager {

    func fetchSchedules() async {
        guard let url = URL(string: "\(baseURL)/schedules/\(currentDeviceId)") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(for: URLRequest(url: url))
            let decoded = try JSONDecoder().decode([ScheduleModel].self, from: data)
            await MainActor.run { self.schedules = decoded }
        } catch {
            print("Помилка розкладу: \(error)")
        }
    }

    func addSchedule(time: String, days: [Int], action: String) async {
        guard let url = URL(string: "\(baseURL)/schedules/\(currentDeviceId)") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = ["time": time, "days": days, "action": action, "is_enabled": true]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        _ = try? await URLSession.shared.data(for: request)
        await fetchSchedules()
    }
    
    @MainActor
    func deleteSchedule(id: String) async {
        self.isProcessing = true
        self.errorMessage = nil
        
        do {
            guard let url = URL(string: "\(baseURL)/schedules/\(currentDeviceId)/\(id)") else { return }
            var request = URLRequest(url: url)
            request.httpMethod = "DELETE"
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                self.schedules.removeAll { $0.id == id }
                print("✅ Розклад успішно видалено")
            } else {
                self.errorMessage = "Помилка видалення розкладу на сервері"
            }
        } catch {
            self.errorMessage = "Помилка мережі при видаленні розкладу"
        }
        
        self.isProcessing = false
    }
}
