import SwiftUI

struct BatteryDetailView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Allgemeiner Status")) {
                HStack {
                    Text("Prozent")
                    Spacer()
                    Text("\(ble.telemetry.batteryPercentage)%")
                }
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
                HStack {
                    Text("Temperatur")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.batteryTemp))
                }
            }

            Section(header: Text("Zellspannungen (BMS)")) {
                ForEach(0..<15, id: \.self) { i in
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        Text(formatCellVoltage(i))
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }

    private func formatCellVoltage(_ index: Int) -> String {
        let voltage = ble.telemetry.cellVoltages[index]
        if voltage == 0.0 {
            return "-- V"
        }
        return String(format: "%.3f V", voltage)
    }
}
