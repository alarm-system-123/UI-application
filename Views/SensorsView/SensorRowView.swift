import SwiftUI

struct SensorRow: View {
    let sensor: SensorModel
    let onInfoTap: () -> Void
    
    var body: some View {
        HStack(spacing: 15) {
            // Іконка датчика
            ZStack {
                Circle()
                    .fill(sensor.iconColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                Image(systemName: sensor.iconName)
                    .foregroundColor(sensor.iconColor)
                    .font(.title2)
            }
            
            // Основна інформація
            VStack(alignment: .leading, spacing: 4) {
                Text(sensor.name)
                    .font(.headline)
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(sensor.online ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    Text(sensor.online ? "В мережі" : "Офлайн")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            // Батарея та статус (Коротко)
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Text("\(sensor.batteryPercentage)%")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Image(systemName: "battery.100")
                        .foregroundColor(sensor.batteryPercentage < 20 ? .red : .green)
                        .font(.caption)
                }
                
                Text(sensor.stateDescription)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(sensor.state == true ? .red : .primary)
            }
            
            Button(action: onInfoTap) {
                Image(systemName: "info.circle")
                    .foregroundColor(.blue)
                    .font(.title3)
                    .padding(.leading, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
