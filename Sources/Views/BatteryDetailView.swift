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
                HStack {
                    Text("Stromstärke")
                    Spacer()
                    Text(String(format: "%.2f A", ble.telemetry.current))
                }
            }

            Section(header: Text("Zellspannungen (Live)")) {
                let bmsRegisters = ble.telemetry.rawRegisters[0x05] ?? [:]
                ForEach(0..<16, id: \.self) { i in
                    let regIdx = UInt8(0x40 + i)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        if let data = bmsRegisters[regIdx], data.count >= 2 {
                            let voltage = Double(UInt16(data[0]) | UInt16(data[1]) << 8) / 1000.0
                            Text(String(format: "%.3f V", voltage))
                        } else {
                            Text("--")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
