import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoardIdx = 0
    private let boards = [
        ("Dashboard (DIS)", CommandRegistry.boardDIS),
        ("Controller (MCU)", CommandRegistry.boardMCU),
        ("Bluetooth (BLE)", CommandRegistry.boardBLE),
        ("Batterie (BMS)", CommandRegistry.boardBMS)
    ]

    var body: some View {
        VStack {
            Picker("Hardware-Board", selection: $selectedBoardIdx) {
                ForEach(0..<boards.count, id: \.self) { i in
                    Text(boards[i].0).tag(i)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .padding()

            List {
                Section(header: Text("Echtzeit-Register (Board: 0x\(String(format: "%02X", boards[selectedBoardIdx].1)))")) {
                    ForEach(0..<160, id: \.self) { index in
                        let regIdx = UInt8(index)
                        let boardID = boards[selectedBoardIdx].1
                        HStack {
                            Text(String(format: "0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                            Spacer()
                            Text(formatValue(ble.telemetry.rawRegisters[boardID]?[regIdx]))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                if boards[selectedBoardIdx].1 == CommandRegistry.boardMCU {
                    Section(header: Text("MCU Diagnosedaten")) {
                        DiagRow(label: "Phasenstrom", value: String(format: "%.2f A", ble.telemetry.phaseCurrent))
                        DiagRow(label: "Temperatur", value: String(format: "%.1f °C", ble.telemetry.controllerTemp))
                        DiagRow(label: "FW Startgeschwindigkeit", value: "\(ble.telemetry.fwStartSpeed) km/h")
                        DiagRow(label: "FW Startstrom", value: "\(ble.telemetry.fwInitialCurrent) mA")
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

struct DiagRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value).foregroundColor(.secondary)
        }
    }
}
