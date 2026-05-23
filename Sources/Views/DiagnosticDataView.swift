import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section(header: Text("Board auswählen")) {
                Picker("Ziel-Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }
                .pickerStyle(MenuPickerStyle())
            }

            Section(header: Text("Echtzeit-Register (Live)")) {
                let boardRegisters = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                ForEach(0..<160, id: \.self) { index in
                    let regIdx = UInt8(index)
                    HStack {
                        Text(String(format: "Register 0x%02X", regIdx))
                            .font(.system(.body, design: .monospaced))
                        Spacer()
                        Text(formatValue(boardRegisters[regIdx]))
                            .foregroundColor(.secondary)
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
}
