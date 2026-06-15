import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = CommandRegistry.boardDIS

    var body: some View {
        VStack {
            Picker("Hardware-Board", selection: $selectedBoard) {
                Text("Dashboard").tag(CommandRegistry.boardDIS)
                Text("Controller").tag(CommandRegistry.boardMCU)
                Text("Bluetooth").tag(CommandRegistry.boardBLE)
                Text("Batterie").tag(CommandRegistry.boardBMS)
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
