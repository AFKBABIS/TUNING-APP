import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        VStack {
            Picker("Board", selection: $selectedBoard) {
                Text("Dashboard (DIS)").tag(UInt8(0x01))
                Text("Controller (MCU)").tag(UInt8(0x02))
                Text("Bluetooth (BLE)").tag(UInt8(0x04))
                Text("Batterie (BMS)").tag(UInt8(0x05))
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
