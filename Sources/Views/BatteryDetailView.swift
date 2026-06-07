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
                        .bold()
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
                // BMS Board ID is 0x05, Cell Voltages start at Register 0x40
                ForEach(0..<15, id: \.self) { i in
                    let regIdx = UInt8(0x40 + i)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        if let data = ble.telemetry.rawRegisters[0x05]?[regIdx], data.count >= 2 {
                            let voltage = Double(UInt16(data[0]) | UInt16(data[1]) << 8) / 1000.0
                            Text(String(format: "%.3f V", voltage))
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
