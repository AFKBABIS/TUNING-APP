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
                let regs = ble.telemetry.rawRegisters[selectedBoard] ?? [:]
                let keys = regs.keys.sorted()

                if keys.isEmpty {
                    Text("Keine Daten für dieses Board verfügbar.")
                        .foregroundColor(.secondary)
                        .font(.italic(.body)())
                } else {
                    ForEach(keys, id: \.self) { key in
                        HStack {
                            Text(String(format: "Register 0x%02X", key))
                                .font(.system(.body, design: .monospaced))
                            Spacer()
                            Text(formatValue(regs[key]))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            if selectedBoard == 0x05 { // BMS Specific
                Section(header: Text("Zellspannungen (BMS)")) {
                    let voltages = ble.telemetry.getCellVoltages()
                    if voltages.isEmpty {
                        Text("Zellspannungen werden geladen...")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(0..<voltages.count, id: \.self) { i in
                            HStack {
                                Text("Zelle \(i + 1)")
                                Spacer()
                                Text(String(format: "%.3f V", voltages[i]))
                                    .font(.system(.body, design: .monospaced))
                            }
                        }

                        let avg = voltages.reduce(0, +) / Double(voltages.count)
                        let diff = (voltages.max() ?? 0) - (voltages.min() ?? 0)

                        HStack {
                            Text("Durchschnitt")
                            Spacer()
                            Text(String(format: "%.3f V", avg))
                        }
                        .font(.footnote)

                        HStack {
                            Text("Delta (Balance)")
                            Spacer()
                            Text(String(format: "%.3f V", diff))
                                .foregroundColor(diff > 0.03 ? .red : .green)
                        }
                        .font(.footnote)
                    }
                }
            }

            Section(header: Text("System-Info")) {
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
                HStack {
                    Text("Controller Temp")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.controllerTemp))
                }
                HStack {
                    Text("Batterie Temp")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.batteryTemp))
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
