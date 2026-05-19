import SwiftUI

struct DiagnosticDataView: View {
    @ObservedObject var ble: BLEService
    @State private var selectedBoard: UInt8 = 0x01

    var body: some View {
        List {
            Section {
                Picker("Hardware Board", selection: $selectedBoard) {
                    Text("DIS").tag(UInt8(0x01))
                    Text("MCU").tag(UInt8(0x02))
                    Text("BLE").tag(UInt8(0x04))
                    Text("BMS").tag(UInt8(0x05))
                }
                .pickerStyle(SegmentedPickerStyle())
            }

            Section(header: Text("Register (Live)")) {
                let registers = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                let sortedIndices = registers.keys.sorted()

                if sortedIndices.isEmpty {
                    Text("Keine Daten für dieses Board empfangen.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(sortedIndices, id: \.self) { regIdx in
                        HStack {
                            Text(String(format: "0x%02X", regIdx))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.blue)
                            Spacer()
                            Text(formatValue(registers[regIdx]))
                                .font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }

            Section(header: Text("Zellspannungen (BMS)")) {
                if ble.telemetry.cellVoltages.isEmpty {
                    Text("Warte auf BMS-Daten...")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(0..<ble.telemetry.cellVoltages.count, id: \.self) { i in
                        HStack {
                            Text("Zelle \(i + 1)")
                            Spacer()
                            Text(String(format: "%.3f V", ble.telemetry.cellVoltages[i]))
                        }
                    }

                    let minV = ble.telemetry.cellVoltages.min() ?? 0
                    let maxV = ble.telemetry.cellVoltages.max() ?? 0
                    HStack {
                        Text("Zelldifferenz")
                        Spacer()
                        Text(String(format: "%.3f V", maxV - minV))
                            .foregroundColor(maxV - minV > 0.05 ? .red : .green)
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
            }
        }
        .navigationTitle("Diagnose")
    }

    private func formatValue(_ data: Data?) -> String {
        guard let data = data else { return "--" }
        return data.map { String(format: "%02X", $0) }.joined()
    }
}
