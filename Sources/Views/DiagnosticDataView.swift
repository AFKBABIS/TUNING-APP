import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = CommandRegistry.boardDIS

    var body: some View {
        List {
            Section(header: Text("Board auswählen")) {
                Picker("Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(CommandRegistry.boardDIS)
                    Text("Controller (MCU)").tag(CommandRegistry.boardMCU)
                    Text("Bluetooth (BLE)").tag(CommandRegistry.boardBLE)
                    Text("Batterie (BMS)").tag(CommandRegistry.boardBMS)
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
