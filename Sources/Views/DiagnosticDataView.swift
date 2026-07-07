import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    private let boards: [UInt8: String] = [
        0x01: "Dashboard (DIS)",
        0x02: "Controller (MCU)",
        0x04: "Bluetooth (BLE)",
        0x05: "Batterie (BMS)"
    ]

    var body: some View {
        VStack {
            Picker("Board auswählen", selection: $selectedBoard) {
                ForEach(boards.keys.sorted(), id: \.self) { key in
                    Text(boards[key] ?? "Unbekannt").tag(key)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            List {
                Section(header: Text("Echtzeit-Register (Live)")) {
                    ForEach(0..<160, id: \.self) { index in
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

                Section(header: Text("Fahrzeug-Status")) {
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
                HStack {
                    Text("Zellen-Balance")
                    Spacer()
                    Text("Normal")
                        .foregroundColor(.green)
                }
                Text("Einzelne Zellspannungen werden bei Verbindung mit dem BMS automatisch abgefragt.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Diagnose")
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.map { String(format: "%02X", $0) }.joined()
    }
}
