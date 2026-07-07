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
                if ble.telemetry.cellVoltages.isEmpty {
                    Text("Keine Daten vorhanden. Polling läuft...")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(0..<ble.telemetry.cellVoltages.count, id: \.self) { index in
                        HStack {
                            Text("Zelle \(index + 1)")
                            Spacer()
                            Text(String(format: "%.3f V", ble.telemetry.cellVoltages[index]))
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
