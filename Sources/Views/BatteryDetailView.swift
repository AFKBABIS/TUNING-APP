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
                    let reg = UInt8(0x40 + i)
                    let voltage = getCellVoltage(reg: reg)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        Text(voltage > 0 ? String(format: "%.3f V", voltage) : "--")
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }

    private func getCellVoltage(reg: UInt8) -> Double {
        if let data = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[reg], data.count >= 2 {
            let raw = UInt16(data[0]) | UInt16(data[1]) << 8
            return Double(raw) / 1000.0
        }
        return 0.0
    }
}
