import Foundation

struct EventModel: Identifiable, Codable {
    var id: String
    var timestamp: String
    var event_type: String
    var title: String
    var message: String
    
    var parsedDate: Date {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: timestamp) ?? Date()
    }
}
