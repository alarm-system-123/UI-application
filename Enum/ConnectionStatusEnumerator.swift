import SwiftUI

enum ConnectionStatus {
    case checking
    case online
    case offline
    
    var title: String {
        switch self {
        case .checking: return "Перевірка..."
        case .online: return "В мережі"
        case .offline: return "Немає зв'язку"
        }
    }
    
    var color: Color {
        switch self {
        case .checking: return .orange
        case .online: return .green
        case .offline: return .red
        }
    }
}
