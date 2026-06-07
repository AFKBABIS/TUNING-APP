import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    let boards: [UInt8: String] = [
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
                Section(header: Text("Register-Inspektor (Live)")) {
                    ForEach(0..<160, id: \.self) { index in
                        let regIdx = UInt8(index)
                        HStack {
                            Text(String(format: "0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(formatValue(ble.telemetry.rawRegisters[selectedBoard]?[regIdx]))
                                .font(.system(.body, design: .monospaced))
                        }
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
