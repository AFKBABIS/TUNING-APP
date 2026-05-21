import SwiftUI

struct BatteryDetailView: View {
    @ObservedObject var ble: BLEService

    var body: some View {
        List {
            Section(header: Text("Allgemeiner Status")) {
                HStack {
                    Text("Ladestand")
                    Spacer()
                    Text("\(ble.telemetry.batteryPercentage)%")
                }
                HStack {
                    Text("Gesamtspannung")
                    Spacer()
                    Text(String(format: "%.2f V", ble.telemetry.voltage))
                }
                HStack {
                    Text("Temperatur")
                    Spacer()
                    Text(String(format: "%.1f °C", ble.telemetry.batteryTemp))
                }
                HStack {
                    Text("Stromstärke")
                    Spacer()
                    Text(String(format: "%.2f A", ble.telemetry.current))
                }
            }

            Section(header: Text("Einzelzellspannungen")) {
                let bmsRegs = ble.telemetry.rawRegisters[0x05] ?? [:]
                if bmsRegs.isEmpty {
                    Text("Keine Daten verfügbar. Bitte warten...")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(0x40...0x4F, id: \.self) { reg in
                        let regIdx = UInt8(reg)
                        if let data = bmsRegs[regIdx], data.count >= 2 {
                            let voltage = Double(UInt16(data[0]) | UInt16(data[1]) << 8) / 1000.0
                            HStack {
                                Text("Zelle \(reg - 0x3F)")
                                Spacer()
                                Text(String(format: "%.3f V", voltage))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Akkudetails")
    }
}
