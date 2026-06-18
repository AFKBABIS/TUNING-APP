import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        VStack {
            Picker("Hardware-Board", selection: $selectedBoard) {
                Text("Dashboard (DIS)").tag(UInt8(0x01))
                Text("Controller (MCU)").tag(UInt8(0x02))
                Text("Bluetooth (BLE)").tag(UInt8(0x04))
                Text("Batterie (BMS)").tag(UInt8(0x05))
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            List {
                Section(header: Text("Live-Register (0x00 - 0xA0)")) {
                    ForEach(0..<161, id: \.self) { index in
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

                Section(header: Text("System-Info")) {
                    HStack {
                        Text("MCU-Spannung")
                        Spacer()
                        Text(String(format: "%.2f V", ble.telemetry.mcuVoltage))
                    }
                    HStack {
                        Text("Phasenstrom")
                        Spacer()
                        Text(String(format: "%.2f A", ble.telemetry.phaseCurrent))
                    }
                }
            }
        }
        .navigationTitle("Tiefendiagnose")
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}
