import SwiftUI

struct SecurityControlView: View {
    @Environment(SecuritySystemManager.self) private var manager
    
    var body: some View {
        VStack(spacing: 30) {
            HStack {
                Circle()
                    .fill(manager.connectionStatus.color)
                    .frame(width: 10, height: 10)
                Text(manager.connectionStatus.title)
                    .font(.caption)
                    .foregroundColor(.gray)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            VStack(spacing: 10) {
                Text("Система безпеки")
                    .font(.headline)
                    .foregroundColor(.gray)
                
                if manager.isProcessing {
                    ProgressView()
                        .scaleEffect(1.5)
                        .frame(height: 40)
                } else {
                    Text(manager.currentState.localizedTitle)
                        .font(.title2)
                        .fontWeight(.black)
                        .foregroundColor(colorForState(manager.currentState))
                        .frame(height: 40)
                    
                    if manager.currentState == .pairingMode {
                        Text("Увімкніть живлення нового датчика для сполучення")
                            .font(.caption)
                            .foregroundColor(.blue)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
            }
            .padding(.top, manager.currentState == .pairingMode ? 20 : 40) // Трохи підтягуємо вгору
            
            Divider()
            
            // КЕРУВАННЯ
            VStack(spacing: 15) {
                Text("Керування")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                // Кнопка ЗНЯТИ З ОХОРОНИ (Тепер вона також скасовує Pairing Mode!)
                ActionButton(
                    title: "ЗНЯТИ З ОХОРОНИ",
                    icon: "lock.open.fill",
                    color: .green,
                    // Дозволяємо натискати, якщо активний pairingMode, щоб його вимкнути
                    isDisabled: manager.isProcessing || (manager.currentState == .disarmed && manager.currentState != .pairingMode) || manager.connectionStatus != .online
                ) {
                    Task { await manager.changeState(to: .disarmed) }
                }
                
                HStack(spacing: 15) {
                    ActionButton(
                        title: "ПОВНА",
                        icon: "lock.fill",
                        color: .red,
                        isDisabled: manager.isProcessing || manager.currentState == .armedFull || manager.connectionStatus != .online
                    ) {
                        Task { await manager.changeState(to: .armedFull) }
                    }
                    
                    ActionButton(
                        title: "НІЧ (ЧАСТКОВА)",
                        icon: "moon.fill",
                        color: .orange,
                        isDisabled: manager.isProcessing || manager.currentState == .armedPartial || manager.connectionStatus != .online
                    ) {
                        Task { await manager.changeState(to: .armedPartial) }
                    }
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            // ПОМИЛКИ (Без змін)
            if let error = manager.errorMessage {
                Text(error)
                    .font(.footnote)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.red.cornerRadius(10))
            }
        }
    }
    
    private func colorForState(_ state: SecurityState) -> Color {
        switch state {
        case .disarmed: return .green
        case .armedFull: return .red
        case .armedPartial: return .orange
        case .pairingMode: return .blue
        case .unknown: return .gray
        }
    }
}
