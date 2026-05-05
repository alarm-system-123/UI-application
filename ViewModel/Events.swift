import Foundation

extension SecuritySystemManager{

    @MainActor
    func fetchEvents() async {
        guard let url = URL(string: "\(baseURL)/events/\(currentDeviceId)") else { return }
        do {
            let (data, response) = try await URLSession.shared.data(for: URLRequest(url: url))
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                let decoded = try JSONDecoder().decode([EventModel].self, from: data)
                self.events = decoded
            }
        } catch {
            print("Помилка завантаження історії: \(error)")
        }
    }
}
