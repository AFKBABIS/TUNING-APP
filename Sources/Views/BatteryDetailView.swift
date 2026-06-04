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
                ForEach(0..<10, id: \.self) { i in
                    let reg = CommandRegistry.regBmsCellsStart + UInt8(i)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        if let data = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[reg], data.count >= 2 {
                            let voltage = Double(UInt16(data[0]) | UInt16(data[1]) << 8) / 1000.0
                            Text(String(format: "%.3f V", voltage))
                                .font(.system(.body, design: .monospaced))
                        } else {
                            Text("-- V")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
