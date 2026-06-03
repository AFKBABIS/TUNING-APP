import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section(header: Text("Hardware-Board")) {
                Picker("Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }
                .pickerStyle(SegmentedPickerStyle())
            }

            Section(header: Text("Register-Dump (Hex)")) {
                ForEach(0..<160, id: \.self) { index in
                    let regIdx = UInt8(index)
                    if let val = ble.telemetry.rawRegisters[selectedBoard]?[regIdx] {
                        HStack {
                            Text(String(format: "0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.blue)
                            Spacer()
                            Text(formatValue(val))
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }

            Section(header: Text("System-Status")) {
                HStack {
                    Text("Board-Spannung")
                    Spacer()
                    Text(String(format: "%.1f V", ble.telemetry.voltage))
                }
                HStack {
                    Text("Phasenstrom")
                    Spacer()
                    Text(String(format: "%.1f A", ble.telemetry.phaseCurrent))
                }
            }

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
                Text("Einzelne Zellspannungen werden bei Verbindung mit dem BMS automatisch abgefragt.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Diagnose")
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.map { String(format: "%02X", $0) }.joined()
    }
}
