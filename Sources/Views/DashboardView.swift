import SwiftUI

struct DashboardView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        ScrollView {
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
                .frame(width: 200, height: 200)
                .padding(.top)

                // Main Stats
                HStack(spacing: 40) {
                    VStack {
                        Image(systemName: "bolt.fill")
                            .font(.title)
                        Text("\(ble.telemetry.batteryPercentage)%")
                            .font(.headline)
                        Text("Batterie")
                            .font(.caption)
                    }

                    VStack {
                        Image(systemName: "thermometer")
                            .font(.title)
                        Text("\(Int(ble.telemetry.controllerTemp))°C")
                            .font(.headline)
                        Text("MCU Temp")
                            .font(.caption)
                    }

                    VStack {
                        Image(systemName: "road.lanes")
                            .font(.title)
                        Text(String(format: "%.1f", ble.telemetry.totalMileage))
                            .font(.headline)
                        Text("Kilometer")
                            .font(.caption)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(15)

                // Advanced Stats
                VStack(spacing: 10) {
                    StatRow(label: "Spannung", value: String(format: "%.1f V", ble.telemetry.voltage))
                    StatRow(label: "Stromstärke", value: String(format: "%.1f A", ble.telemetry.current))
                    StatRow(label: "Phasenstrom", value: String(format: "%.1f A", ble.telemetry.phaseCurrent))
                    StatRow(label: "Leistung", value: String(format: "%.0f W", ble.telemetry.voltage * ble.telemetry.current))
                }
                .padding()

                Spacer()
            }
        }
        .navigationTitle("Tacho")
    }
}

struct StatRow: View {
    var label: String
    var value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced))
        }
    }
}
