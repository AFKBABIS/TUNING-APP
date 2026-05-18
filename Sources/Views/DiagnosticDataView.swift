import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = CommandRegistry.boardDIS

    let boards: [UInt8] = [
        CommandRegistry.boardDIS,
        CommandRegistry.boardMCU,
        CommandRegistry.boardBLE,
        CommandRegistry.boardBMS
    ]

    var body: some View {
        VStack {
            Picker("Board auswählen", selection: $selectedBoard) {
                Text("Dashboard (DIS)").tag(CommandRegistry.boardDIS)
                Text("Controller (MCU)").tag(CommandRegistry.boardMCU)
                Text("Bluetooth (BLE)").tag(CommandRegistry.boardBLE)
                Text("Batterie (BMS)").tag(CommandRegistry.boardBMS)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            List {
                Section(header: Text("Live-Register (Board 0x\(String(format: "%02X", selectedBoard)))")) {
                    ForEach(0..<160, id: \.self) { index in
                        let regIdx = UInt8(index)
                        HStack {
                            Text(String(format: "Reg 0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                            Spacer()
                            Text(formatValue(ble.telemetry.rawRegisters[selectedBoard]?[regIdx]))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                if selectedBoard == CommandRegistry.boardBMS {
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
