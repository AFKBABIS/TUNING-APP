import SwiftUI

struct BatteryDetailView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Allgemeiner Status")) {
                HStack {
                    Text("Ladestand")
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
                let voltages = ble.telemetry.getCellVoltages()
                if voltages.isEmpty {
                    Text("Daten werden vom BMS geladen...")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(0..<voltages.count, id: \.self) { i in
                        HStack {
                            Text("Zelle \(i + 1)")
                            Spacer()
                            Text(String(format: "%.3f V", voltages[i]))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
