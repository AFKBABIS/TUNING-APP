import SwiftUI

struct DashboardView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        VStack(spacing: 20) {
            // Speedometer
            ZStack {
                Circle()
                    .stroke(lineWidth: 10)
                    .opacity(0.3)
                    .foregroundColor(.blue)

                VStack {
                    Text("\(Int(ble.telemetry.speed))")
                        .font(.system(size: 80, weight: .bold, design: .rounded))
                    Text("km/h")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 250, height: 250)
            .padding()

            // Main Stats
            HStack(spacing: 30) {
                StatView(title: "Akku", value: "\(ble.telemetry.batteryPercentage)%", icon: "battery.100")
                StatView(title: "Reichweite", value: String(format: "%.1f km", ble.telemetry.remainingRange), icon: "map")
                StatView(title: "Gesamt", value: String(format: "%.1f km", ble.telemetry.totalMileage), icon: "road.lanes")
            }

            // Power Stats
            Grid {
                GridRow {
                    StatBox(title: "Strom", value: String(format: "%.1f A", ble.telemetry.current))
                    StatBox(title: "Spannung", value: String(format: "%.1f V", ble.telemetry.voltage))
                }
                GridRow {
                    StatBox(title: "Leistung", value: "\(Int(ble.telemetry.voltage * ble.telemetry.current)) W")
                    StatBox(title: "Temp (ESC)", value: String(format: "%.1f °C", ble.telemetry.controllerTemp))
                }
            }
            .padding()

            Spacer()

            // Lock Button
            Button(action: {
                // Toggle lock logic
            }) {
                HStack {
                    Image(systemName: "lock.fill")
                    Text("Roller sperren")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .padding()
        }
        .navigationTitle("Tacho")
    }
}

struct StatView: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.blue)
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct StatBox: View {
    let title: String
    let value: String

    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(.body, design: .monospaced))
                .bold()
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(8)
    }
}
