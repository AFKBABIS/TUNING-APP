import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = CommandRegistry.boardDIS

    var body: some View {
        VStack {
            Picker("Hardware Board", selection: $selectedBoard) {
                Text("Dashboard (DIS)").tag(CommandRegistry.boardDIS)
                Text("Controller (MCU)").tag(CommandRegistry.boardMCU)
                Text("Bluetooth (BLE)").tag(CommandRegistry.boardBLE)
                Text("Batterie (BMS)").tag(CommandRegistry.boardBMS)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            List {
                Section(header: Text("Echtzeit-Register (Live)")) {
                    ForEach(0..<160, id: \.self) { index in
                        let regIdx = UInt8(index)
                        HStack {
                            Text(String(format: "Register 0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                            Spacer()
                            Text(formatValue(ble.telemetry.rawRegisters[selectedBoard]?[regIdx]))
                                .foregroundColor(.secondary)
                                .font(.system(.body, design: .monospaced))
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

                        if !ble.telemetry.cellVoltages.isEmpty {
                            ForEach(0..<ble.telemetry.cellVoltages.count, id: \.self) { idx in
                                HStack {
                                    Text("Zelle \(idx + 1)")
                                    Spacer()
                                    Text(String(format: "%.3f V", ble.telemetry.cellVoltages[idx]))
                                }
                            }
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
