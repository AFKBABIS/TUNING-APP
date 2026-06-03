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
                ForEach(0..<16, id: \.self) { index in
                    let voltage = ble.telemetry.cellVoltages[index]
                    if voltage > 0 {
                        HStack {
                            Text("Zelle \(index + 1)")
                            Spacer()
                            Text(String(format: "%.3f V", voltage))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(voltage < 3.0 ? .red : .primary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
