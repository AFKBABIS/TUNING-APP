import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        VStack {
            Picker("Board auswählen", selection: $selectedBoard) {
                Text("DIS").tag(UInt8(0x01))
                Text("MCU").tag(UInt8(0x02))
                Text("BLE").tag(UInt8(0x04))
                Text("BMS").tag(UInt8(0x05))
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            List {
                Section(header: Text("Echtzeit-Register (Board 0x\(String(format: "%02X", selectedBoard)))")) {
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

                Section(header: Text("Hinweis")) {
                    Text("Register werden im Hintergrund blockweise abgefragt. Es kann einige Sekunden dauern, bis alle Werte aktualisiert sind.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Diagnose")
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.hexEncodedString(options: .upperCase)
    }
}
