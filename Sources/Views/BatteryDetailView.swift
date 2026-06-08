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
                ForEach(0..<14, id: \.self) { index in
                    let regIdx = UInt8(0x40 + index)
                    let cellVoltage = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[regIdx]

                    HStack {
                        Text("Zelle \(index + 1)")
                        Spacer()
                        Text(formatCellVoltage(cellVoltage))
                            .font(.system(.body, design: .monospaced))
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }

    private func formatCellVoltage(_ data: Data?) -> String {
        guard let data = data, data.count >= 2 else { return "-- V" }
        let raw = UInt16(data[0]) | UInt16(data[1]) << 8
        return String(format: "%.3f V", Double(raw) / 1000.0)
    }
}
