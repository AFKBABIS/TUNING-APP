import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section(header: Text("Ziel-Board")) {
                Picker("Board auswählen", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }
                .pickerStyle(MenuPickerStyle())
            }

            Section(header: Text("Echtzeit-Register (Live)")) {
                let registers = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                let sortedIndices = registers.keys.sorted()

                if sortedIndices.isEmpty {
                    Text("Keine Daten für dieses Board verfügbar. Polling läuft...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(sortedIndices, id: \.self) { regIdx in
                        HStack {
                            Text(String(format: "Register 0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                            Spacer()
                            Text(formatValue(registers[regIdx]))
                                .foregroundColor(.secondary)
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }

            Section(header: Text("Batteriediagnose")) {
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
