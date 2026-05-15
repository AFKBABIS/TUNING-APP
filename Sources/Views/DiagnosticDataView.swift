import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    let boardNames: [UInt8: String] = [
        0x01: "Dashboard (DIS)",
        0x02: "Controller (MCU)",
        0x04: "Bluetooth (BLE)",
        0x05: "Batterie (BMS)"
    ]

    let knownRegisters: [UInt8: String] = [
        0x10: "Seriennummer",
        0x1A: "BMS Spannung",
        0x1C: "BMS Temperatur",
        0x1F: "MCU Spannung",
        0x25: "MCU Temperatur",
        0x26: "Geschwindigkeit",
        0x74: "Fahrmodus",
        0x7C: "TCS Status",
        0x7D: "Features (Cruise/Lock)",
        0x82: "KERS Level",
        0x93: "Tempolimit",
        0xB5: "Batterie %",
        0xB7: "Gesamtkilometer",
        0xBD: "Stromstärke"
    ]

    var body: some View {
        VStack {
            Picker("Board auswählen", selection: $selectedBoard) {
                ForEach(Array(boardNames.keys).sorted(), id: \.self) { key in
                    Text(boardNames[key] ?? "Unbekannt").tag(key)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            List {
                Section(header: Text("Echtzeit-Register (Live)")) {
                    ForEach(0..<160, id: \.self) { index in
                        let regIdx = UInt8(index)
                        HStack {
                            VStack(alignment: .leading) {
                                Text(String(format: "Register 0x%02X", regIdx))
                                    .font(.system(.body, design: .monospaced))
                                if let name = knownRegisters[regIdx], selectedBoard == 0x01 || (selectedBoard == 0x02 && (regIdx == 0x25 || regIdx == 0x1F)) || (selectedBoard == 0x05 && (regIdx == 0x1A || regIdx == 0x1C)) {
                                     Text(name)
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                            }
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
