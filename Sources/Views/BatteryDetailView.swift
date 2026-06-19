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
                    let regIdx = CommandRegistry.regBmsCells + UInt8(i)
                    let cellData = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[regIdx]
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        if let data = cellData, data.count >= 2 {
                            let voltageRaw = UInt16(data[0]) | UInt16(data[1]) << 8
                            Text(String(format: "%.3f V", Double(voltageRaw) / 1000.0))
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
