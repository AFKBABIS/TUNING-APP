import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = CommandRegistry.boardDIS

    private let boards = [
        ("Dashboard (DIS)", CommandRegistry.boardDIS),
        ("Controller (MCU)", CommandRegistry.boardMCU),
        ("Bluetooth (BLE)", CommandRegistry.boardBLE),
        ("Batterie (BMS)", CommandRegistry.boardBMS)
    ]

    var body: some View {
        List {
            Section(header: Text("Hardware-Auswahl")) {
                Picker("Board", selection: $selectedBoard) {
                    ForEach(boards, id: \.1) { name, id in
                        Text(name).tag(id)
                    }
                }
                .pickerStyle(MenuPickerStyle())
            }

            Section(header: Text("Echtzeit-Register (Live)")) {
                let boardData = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                let indices = boardData.keys.sorted()

                if indices.isEmpty {
                    Text("Keine Daten für dieses Board verfügbar. Polling läuft...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(indices, id: \.self) { regIdx in
                        HStack {
                            Text(String(format: "Register 0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                            Spacer()
                            Text(formatValue(boardData[regIdx]))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            if selectedBoard == CommandRegistry.boardBMS {
                Section(header: Text("BMS Zellspannungen")) {
                    ForEach(0..<ble.telemetry.cellVoltages.count, id: \.self) { i in
                        HStack {
                            Text("Zelle \(i + 1)")
                            Spacer()
                            Text(String(format: "%.3f V", ble.telemetry.cellVoltages[i]))
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }

            Section(header: Text("Info")) {
                Text("Das Polling erfolgt sequenziell über alle Hardware-Boards, um die Bluetooth-Bandbreite zu schonen.")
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
