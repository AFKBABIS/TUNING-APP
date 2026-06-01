import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section(header: Text("Hardware-Board auswählen")) {
                Picker("Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }
                .pickerStyle(SegmentedPickerStyle())
            }

            Section(header: Text("Echtzeit-Register (Live)")) {
                ForEach(0..<160, id: \.self) { index in
                    let regIdx = UInt8(index)
                    HStack {
                        Text(String(format: "Register 0x%02X", regIdx))
                            .font(.system(.body, design: .monospaced))
                        Spacer()
                        Text(formatValue(ble.telemetry.rawRegisters[selectedBoard]?[regIdx]))
                            .foregroundColor(.secondary)
                    }
                }
            }

            if selectedBoard == 0x05 {
                Section(header: Text("BMS Zellen-Informationen")) {
                    ForEach(0x40..<0x50, id: \.self) { reg in
                        let regIdx = UInt8(reg)
                        let cellIdx = reg - 0x40 + 1
                        HStack {
                            Text("Zelle \(cellIdx)")
                            Spacer()
                            Text(formatVoltage(ble.telemetry.rawRegisters[0x05]?[regIdx]))
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }

            Section(header: Text("Allgemeine Info")) {
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
                Text("Technische Ansichten verwenden Monospace-Schriftarten zur besseren Lesbarkeit von Hex-Daten.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Diagnose")
    }

    private func formatVoltage(_ data: Data?) -> String {
        guard let data = data, data.count >= 2 else { return "-- V" }
        let raw = UInt16(data[0]) | UInt16(data[1]) << 8
        return String(format: "%.3f V", Double(raw) / 1000.0)
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.map { String(format: "%02X", $0) }.joined()
    }
}
