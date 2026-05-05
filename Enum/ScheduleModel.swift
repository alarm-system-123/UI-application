import Foundation

struct ScheduleModel: Identifiable, Codable {
    var id: String?
    var time: String
    var days: [Int]
    var action: String
    var is_enabled: Bool
    
    var daysDisplay: String {
        let dayNames = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Нд"]
        return days.sorted().map { dayNames[$0] }.joined(separator: ", ")
    }
}
