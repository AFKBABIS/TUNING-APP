import SwiftUI

struct BatteryDetailView: View {
    @ObservedObject var ble: BLEService

    private func colorForVoltage(_ v: Double) -> Color {
        if v > 4.1 { return .green }
        if v > 3.4 { return .primary }
        if v > 3.0 { return .orange }
        return .red
    }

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
                if ble.telemetry.bmsCells.isEmpty {
                    Text("Lade Zellspannungen...")
                        .foregroundColor(.secondary)
                        .italic()
                } else {
                    ForEach(0..<ble.telemetry.bmsCells.count, id: \.self) { index in
                        HStack {
                            Text("Zelle \(index + 1)")
                            Spacer()
                            Text(String(format: "%.3f V", ble.telemetry.bmsCells[index]))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(colorForVoltage(ble.telemetry.bmsCells[index]))
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
