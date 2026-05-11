import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Erweiterte Telemetrie")) {
                ForEach(0..<100) { i in
                    HStack {
                        Text("Register 0x\(String(format: "%02X", i))")
                        Spacer()
                        Text("\(Int.random(in: 0...65535))")
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section(header: Text("BMS Detaildaten")) {
                ForEach(0..<20) { i in
                    HStack {
                        Text("Batteriezelle \(i+1)")
                        Spacer()
                        Text(String(format: "%.3f V", 3.6 + Double.random(in: -0.1...0.1)))
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .navigationTitle("Diagnose")
    }
}
