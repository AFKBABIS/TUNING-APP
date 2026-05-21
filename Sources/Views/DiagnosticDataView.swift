import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section(header: Text("Board Auswahl")) {
                Picker("Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }
                .pickerStyle(SegmentedPickerStyle())
            }

            Section(header: Text("Echtzeit-Register (Live)")) {
                let boardRegisters = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                // Display up to 160 registers (0x00 to 0x9F)
                ForEach(0..<160, id: \.self) { index in
                    let regIdx = UInt8(index)
                    HStack {
                        Text(String(format: "0x%02X", regIdx))
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 50, alignment: .leading)

                        Divider()

                        Text(formatValue(boardRegisters[regIdx]))
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(boardRegisters[regIdx] != nil ? .primary : .secondary)

                        Spacer()
                    }
                }
            }

            Section(header: Text("Batteriediagnose (BMS)")) {
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }

                let bmsRegs = ble.telemetry.rawRegisters[0x05] ?? [:]
                if !bmsRegs.isEmpty {
                    DisclosureGroup("Einzelne Zellspannungen") {
                        ForEach(0x40...0x4F, id: \.self) { reg in
                            let regIdx = UInt8(reg)
                            if let data = bmsRegs[regIdx], data.count >= 2 {
                                let voltage = Double(UInt16(data[0]) | UInt16(data[1]) << 8) / 1000.0
                                HStack {
                                    Text("Zelle \(reg - 0x3F)")
                                    Spacer()
                                    Text(String(format: "%.3f V", voltage))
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
        return data.map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}
