import Foundation

enum SecurityState: String, Codable, CaseIterable {
    case armedFull = "armed"
    case armedPartial = "partial"
    case pairingMode = "pairing mode"
    case disarmed = "disarmed"
    case unknown = "unknown"
    
    var localizedTitle: String {
        switch self {
        case .armedFull: return "ПОВНА ОХОРОНА"
        case .armedPartial: return "ЧАСТКОВА (НІЧ)"
        case .pairingMode: return "РЕЖИМ СПАРЕННЯ"
        case .disarmed: return "ЗНЯТО З ОХОРОНИ"
        case .unknown: return "НЕВІДОМО"
        }
    }
}
