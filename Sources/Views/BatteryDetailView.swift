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
                    Text("Ladezyklen")
                    Spacer()
                    Text(formatBmsValue(index: CommandRegistry.regBmsCycleCount, unit: ""))
                }
            }

            Section(header: Text("Zellspannungen (BMS)")) {
                ForEach(0..<16, id: \.self) { i in
                    let regIdx = CommandRegistry.regBmsCellBase + UInt8(i)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        Text(formatCellVoltage(regIdx))
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }

    private func formatCellVoltage(_ index: UInt8) -> String {
        guard let data = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[index], data.count >= 2 else {
            return "-- V"
        }
        let voltageRaw = UInt16(data[0]) | UInt16(data[1]) << 8
        return String(format: "%.3f V", Double(voltageRaw) / 1000.0)
    }

    private func formatBmsValue(index: UInt8, unit: String) -> String {
        guard let data = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[index], data.count >= 2 else {
            return "--"
        }
        let val = UInt16(data[0]) | UInt16(data[1]) << 8
        return "\(val)\(unit)"
    }
}
