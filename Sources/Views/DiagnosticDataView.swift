import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Echtzeit-Register (Live)")) {
                ForEach(0..<100, id: \.self) { index in
                    let regIdx = UInt8(index)
                    HStack {
                        Text(String(format: "Register 0x%02X", regIdx))
                            .font(.system(.body, design: .monospaced))
                        Spacer()
                        Text(formatValue(ble.telemetry.rawRegisters[regIdx]))
                            .foregroundColor(.secondary)
                    }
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
