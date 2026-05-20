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
                .pickerStyle(SegmentedPickerStyle())
            }

            Section(header: Text("Register (Board 0x\(String(format: "%02X", selectedBoard)))")) {
                let registers = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                if registers.isEmpty {
                    Text("Keine Daten für dieses Board verfügbar. Polling läuft...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(registers.keys.sorted(), id: \.self) { regIdx in
                        HStack {
                            Text(String(format: "0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(formatValue(registers[regIdx]))
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }

            if selectedBoard == 0x05 {
                Section(header: Text("Zellspannungen (BMS)")) {
                    let bmsRegs = ble.telemetry.rawRegisters[0x05] ?? [:]
                    ForEach(0x40...0x4F, id: \.self) { regIdx in
                        let idx = UInt8(regIdx)
                        HStack {
                            Text("Zelle \(idx - 0x3F)")
                            Spacer()
                            if let data = bmsRegs[idx], data.count >= 2 {
                                let voltage = Double(UInt16(data[0]) | UInt16(data[1]) << 8) / 1000.0
                                Text(String(format: "%.3f V", voltage))
                            } else {
                                Text("--")
                            }
                        }
                    }
                }
            }

            Section(header: Text("Zusammenfassung")) {
                HStack {
                    Text("MCU Temp")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.controllerTemp))
                }
                HStack {
                    Text("BMS Temp")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.batteryTemp))
                }
                HStack {
                    Text("Spannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
            }
        }
        .navigationTitle("Diagnose")
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}
