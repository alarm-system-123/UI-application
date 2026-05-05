import SwiftUI

struct SensorModel: Identifiable, Codable, Hashable {
    let id: Int
    var name: String
    let type: Int
    let state: Bool
    let bat: Double
    let online: Bool
    let mac: String
    
    var isMagnetic: Bool { type == 0 }
    
    var typeName: String {
        isMagnetic ? "Герконовий (Двері/Вікно)" : "Інфрачервоний (Рух)"
    }
    
    var iconName: String {
        isMagnetic ? "door.left.hand.closed" : "sensor.tag.radiowaves.forward"
    }
    
    var iconColor: Color {
        isMagnetic ? .blue : .purple
    }
    
    var stateDescription: String {
        if isMagnetic {
            return state ? "Відчинено" : "Зачинено"
        } else {
            return state ? "Рух виявлено" : "Норма"
        }
    }
    
    var batteryPercentage: Int {
        let percentage = ((bat - 3.0) / (4.2 - 3.0)) * 100
        return max(0, min(100, Int(percentage)))
    }
}
