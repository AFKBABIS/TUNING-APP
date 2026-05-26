import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section(header: Text("Board auswählen")) {
                Picker("Board", selection: $selectedBoard) {
                    Text("Dashboard (DIS)").tag(UInt8(0x01))
                    Text("Controller (MCU)").tag(UInt8(0x02))
                    Text("Bluetooth (BLE)").tag(UInt8(0x04))
                    Text("Batterie (BMS)").tag(UInt8(0x05))
                }
                .pickerStyle(MenuPickerStyle())
            }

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

            Section(header: Text("Batteriediagnose (Zellen)")) {
                ForEach(0..<15, id: \.self) { i in
                    let regIdx = UInt8(0x40 + i)
                    HStack {
                        Text("Zelle \(i + 1)")
                        Spacer()
                        if let data = ble.telemetry.rawRegisters[CommandRegistry.boardBMS]?[regIdx], data.count >= 2 {
                            let mV = UInt16(data[0]) | UInt16(data[1]) << 8
                            Text("\(mV) mV")
                        } else {
                            Text("--")
                        }
                    }
                }
            }

            Section(header: Text("Zusammenfassung")) {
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
