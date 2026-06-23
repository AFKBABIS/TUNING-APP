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
                    let reg = CommandRegistry.regBmsCellStart + UInt8(i * 2)
                    let voltage = getVoltage(board: CommandRegistry.boardBMS, reg: reg)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        Text(voltage > 0 ? String(format: "%.3f V", voltage) : "--")
                            .foregroundColor(voltage > 0 ? .primary : .secondary)
                            .font(.system(.body, design: .monospaced))
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }

    private func getVoltage(board: UInt8, reg: UInt8) -> Double {
        guard let data = ble.telemetry.rawRegisters[board]?[reg], data.count >= 2 else { return 0.0 }
        let raw = UInt16(data[0]) | UInt16(data[1]) << 8
        return Double(raw) / 1000.0
    }
}
