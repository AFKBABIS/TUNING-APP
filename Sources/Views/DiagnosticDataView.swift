import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section(header: Text("Board Auswahl")) {
                Picker("Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }
                .pickerStyle(MenuPickerStyle())
            }

            Section(header: Text("Echtzeit-Register (Live)")) {
                ForEach(0..<161, id: \.self) { index in
                    let regIdx = UInt8(index)
                    HStack {
                        Text(String(format: "Reg 0x%02X", regIdx))
                            .font(.system(.body, design: .monospaced))
                        Spacer()
                        Text(formatValue(ble.telemetry.rawRegisters[selectedBoard]?[regIdx]))
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section(header: Text("Batteriediagnose")) {
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }

                ForEach(0..<10, id: \.self) { i in
                    let reg = CommandRegistry.regBmsCellStart + UInt8(i)
                    let voltageData = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[reg]
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        Text(formatCellVoltage(voltageData))
                            .font(.system(.body, design: .monospaced))
                    }
                }
            }
        }
        .navigationTitle("Diagnose")
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.map { String(format: "%02X", $0) }.joined()
    }

    private func formatCellVoltage(_ data: Data?) -> String {
        guard let data = data, data.count >= 2 else { return "-- V" }
        let raw = UInt16(data[0]) | UInt16(data[1]) << 8
        return String(format: "%.3f V", Double(raw) / 1000.0)
    }
}
