import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        VStack {
            Picker("Hardware Board", selection: $selectedBoard) {
                Text("Dashboard (DIS)").tag(UInt8(0x01))
                Text("Controller (MCU)").tag(UInt8(0x02))
                Text("Bluetooth (BLE)").tag(UInt8(0x04))
                Text("Batterie (BMS)").tag(UInt8(0x05))
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            List {
                Section(header: Text("Echtzeit-Register (Live)")) {
                    let boardRegisters = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                    let sortedKeys = boardRegisters.keys.sorted()

                    if sortedKeys.isEmpty {
                        Text("Keine Daten für dieses Board empfangen.")
                            .foregroundColor(.secondary)
                            .italic()
                    } else {
                        ForEach(sortedKeys, id: \.self) { regIdx in
                            HStack {
                                Text(String(format: "Reg 0x%02X", regIdx))
                                    .font(.system(.body, design: .monospaced))
                                Spacer()
                                Text(formatValue(boardRegisters[regIdx]))
                                    .font(.system(.body, design: .monospaced))
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }

                if selectedBoard == 0x05 {
                    Section(header: Text("Zellspannungen (BMS)")) {
                        ForEach(0..<ble.telemetry.cellVoltages.count, id: \.self) { index in
                            HStack {
                                Text("Zelle \(index + 1)")
                                Spacer()
                                Text(String(format: "%.3f V", ble.telemetry.cellVoltages[index]))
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
        return data.map { String(format: "%02X", $0) }.joined(" ")
    }
}
