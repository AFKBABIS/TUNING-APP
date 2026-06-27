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
                    Text("Lade Daten...")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(0..<ble.telemetry.cellVoltages.count, id: \.self) { i in
                        HStack {
                            Text("Zelle \(i + 1)")
                            Spacer()
                            Text(String(format: "%.3f V", ble.telemetry.cellVoltages[i]))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
