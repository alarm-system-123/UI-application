import SwiftUI

struct EventRow: View {
    let event: EventModel
    
    var body: some View {
        
        let style = getStyle(for: event)
        
        HStack(alignment: .top, spacing: 16) {
            // Іконка з кольором
            ZStack {
                Circle()
                    .fill(style.color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: style.icon)
                    .foregroundColor(style.color)
                    .font(.system(size: 20, weight: .semibold))
            }
            
            // Текст події
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(event.title)
                        .font(.headline)
                        .foregroundColor(style.color) // Додаємо колір до заголовка для акценту
                    Spacer()
                    Text(formatTime(event.parsedDate))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Text(event.message)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(formatDate(event.parsedDate))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    // РОЗУМНЕ налаштування вигляду: аналізуємо не тільки тип, а й зміст
    func getStyle(for event: EventModel) -> (icon: String, color: Color) {
        switch event.event_type {
        case "alarm":
            return ("bell.fill", .red)
            
        case "system":
            // Розрізняємо стани охорони за ключовими словами
            if event.message.contains("Знято") {
                return ("lock.open.fill", .green)
            } else if event.message.contains("Нічний") {
                return ("moon.stars.fill", .indigo)
            } else {
                return ("lock.fill", .blue) // Повна охорона
            }
            
        case "info":
            if event.title.contains("відновлено") {
                return ("wifi", .green) // Хаб або датчик знову в мережі
            }
            return ("door.left.hand.open", .cyan) // Відкриття дверей в режимі "Знято"
            
        case "warning":
            if event.message.contains("офлайн") {
                return ("sensor.badge.xmark.fill", .orange) // Watchdog: датчик відпав
            } else if event.title.contains("батареї") {
                return ("battery.25", .red) // Низький заряд
            }
            return ("exclamationmark.triangle.fill", .orange)
            
        case "network":
            return ("wifi.slash", .red) // Хаб втратив інтернет
            
        default:
            return ("info.circle.fill", .gray)
        }
    }
    
    // Форматування дати і часу
    func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "uk_UA")
        return formatter.string(from: date)
    }
}
