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
                ForEach(0..<16, id: \.self) { i in
                    let reg = 0x40 + UInt8(i)
                    let voltageData = ble.telemetry.rawRegisters[0x05]?[reg]
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        if let data = voltageData, data.count >= 2 {
                            let mv = UInt16(data[0]) | UInt16(data[1]) << 8
                            Text(String(format: "%.3f V", Double(mv) / 1000.0))
                                .font(.system(.body, design: .monospaced))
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
